--!strict
--!native
const module = {}

const mem_types = require("@self/mem_types")
const paging = require("@self/paging")
const segmentation = require("@self/segmentation")
const fault = require("./fault")
const reg_types = require("./registers/reg_types")
const execution_context = require("./execution_context")

const state = execution_context.state

local memory: buffer
local memsize: number
local a20_enabled: boolean

const UINT8_S = 1
const UINT16_S = 2
const UINT32_S = 4
const A20_MASK = bit32.bnot(bit32.lshift(1, 20))

const function translate_hardware_addr(address: number): number
    return math.min(address, memsize)
end

const function limit_a20(address: number): number
    return bit32.band(address, A20_MASK)
end

const function read_sized_a20(address: number, size: number): number
    local resolved = 0

    for i = 0, size - 1 do
        const hardware_addr = translate_hardware_addr(limit_a20(address + i))
        const value = buffer.readu8(memory, hardware_addr)
        
        resolved = bit32.bor(resolved, bit32.lshift(value, i * 8))
    end

    return resolved
end

const function write_sized_a20(address: number, size: number, value: number): ()
    for i = 0, size - 1 do
        buffer.writeu8(
            memory, 
            translate_hardware_addr(limit_a20(address + i)), 
            bit32.extract(value, i * 8, 8)
        )
    end
end

const function read_u8_phys(address: number): number    
    if (a20_enabled) then
        return buffer.readu8(memory, translate_hardware_addr(address))
    end
    
    --// TODO replace byte by byte with boundry detection + fallback
    return read_sized_a20(address, UINT8_S)
end

const function read_u16_phys(address: number): number
    if (a20_enabled) then
        return buffer.readu16(memory, translate_hardware_addr(address))
    end
    
    return read_sized_a20(address, UINT16_S)
end

const function read_u32_phys(address: number): number
    if (a20_enabled) then
        return buffer.readu32(memory, translate_hardware_addr(address))
    end
    
    return read_sized_a20(address, UINT32_S)
end

const function write_u8_phys(address: number, value: number): boolean
    if (a20_enabled) then
        buffer.writeu8(memory, translate_hardware_addr(address), value)
    else
        write_sized_a20(address, UINT8_S, value)
    end

    --// TODO same as read_u8
    return true
end

const function write_u16_phys(address: number, value: number): boolean
    if (a20_enabled) then
        buffer.writeu16(memory, translate_hardware_addr(address), value)
    else
        write_sized_a20(address, UINT16_S, value)
    end

    return true
end

const function write_u32_phys(address: number, value: number): boolean
    if (a20_enabled) then
        buffer.writeu32(memory, translate_hardware_addr(address), value)
    else
        write_sized_a20(address, UINT32_S, value)
    end

    return true
end

--// For page table walking
const phys_accessors: mem_types.PhysAccessor = {
    read_u8 = read_u8_phys,
    read_u16 = read_u16_phys,
    read_u32 = read_u32_phys,
    write_u8 = write_u8_phys,
    write_u16 = write_u16_phys,
    write_u32 = write_u32_phys,
}

function module.read_u8(address: number, segment: reg_types.Segment): number?
    if (not state.protected) then
        const fault_code = segmentation.validate_access(address, segment, UINT8_S, true, false, false)

        if (fault_code) then
            fault.throw(fault_code)
            return nil
        end

        return read_u8_phys(segmentation.translate_segmented(address, segment))
    end
    
    --// TODO v86 access, normal access
    
    return nil
end

function module.write_u8(address: number, segment: reg_types.Segment, value: number): boolean
    if (not state.protected) then
        const fault_code = segmentation.validate_access(address, segment, UINT8_S, false, true, false)

        if (fault_code) then
            fault.throw(fault_code)
            return false
        end

        write_u8_phys(segmentation.translate_segmented(address, segment), value)
        return true
    end
    
    --// TODO v86 access, normal access
    
    return false
end

function module.set_a20_enabled(state: boolean): ()
    a20_enabled = state
end

function module.reset(reset_conf: mem_types.ResetConf): ()
    memory = buffer.create(reset_conf.memory_size + UINT32_S) --// + 4 for scratch zone
    memsize = reset_conf.memory_size
    a20_enabled = true

    paging.reset(phys_accessors)
    segmentation.reset()
    
    if (reset_conf.randomize_mem) then
        for i = 0, reset_conf.memory_size - 1 do
            buffer.writeu8(memory, i, math.random(0, 255))
        end
    end
end

return module