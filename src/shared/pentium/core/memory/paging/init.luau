--!strict
--!native
const module = {}

const page_types = require("@self/page_types")
const fault = require("../fault")
const execution_context = require("../execution_context")
const mem_types = require("./mem_types")

--// TODO mark 4 MiB pages inop in cpuid

local paged: boolean
local phys_accessors: mem_types.PhysAccessor
local cr3_base: number

const pd_cache: {page_types.TableEntry} = {}
const pt_cache: {{page_types.TableEntry}} = {}
const state = execution_context.state

const ACCESSED_MASK = bit32.lshift(1, 5)
const ENTRY_BASE_MASK = 0xFFFFF000
const UINT8_S = 1
const UINT16_S = 2
const UINT32_S = 4

const function read_entry(table_base: number, index: number): page_types.TableEntry
    const pte_base = table_base + index * 4
    const pte = phys_accessors.read_u32(pte_base)
    
    phys_accessors.write_u32(pte_base, bit32.bor(pte, ACCESSED_MASK)) --// Set accessed bit
    
    return {
        base = bit32.band(pte, ENTRY_BASE_MASK),
        cache_disable = bit32.extract(pte, 4) == 1,
        present = bit32.band(pte, 0b1) == 1,
        user = bit32.extract(pte, 2) == 1,
        writable = bit32.extract(pte, 1) == 1,
        write_thru = bit32.extract(pte, 3) == 1,
    }
end

const function update_pte_effective_flags(pde: page_types.TableEntry, pte: page_types.TableEntry): ()
    pte.present = pte.present and pde.present
    pte.writable = pte.writable and pde.writable
    pte.user = pte.user and pde.user
end

const function get_pte(dir: number, tab: number): page_types.TableEntry
    local local_pt_cache = pt_cache[dir]
    
    if (local_pt_cache) then
        const pte = local_pt_cache[tab]
        if (pte) then return pte end
    else
        local_pt_cache = {}
        pt_cache[dir] = local_pt_cache 
    end

    local pde = pd_cache[dir]
    if (not pde) then
        pde = read_entry(cr3_base, dir)
        pd_cache[dir] = pde
    end

    const pte = read_entry(pde.base, tab)
    update_pte_effective_flags(pde, pte)
    local_pt_cache[tab] = pte

    return pte
end

const function make_error_code(present: boolean, write: boolean, bypass_cpl: boolean): number    
    return bit32.bor(
        if (present) then 0b1 else 0,
        if (write) then 0b10 else 0,
        if (state.cpl ~= 0 and not bypass_cpl) then 0b100 else 0
    )
end

--// Populates cache if needed
const function validate_access(address: number, width: number, w: boolean, bypass_cpl: boolean, pte: page_types.TableEntry): number?
    --// TODO add conditional bypassing for supervisors
    const effective_cpl = if (bypass_cpl) then 0 else state.cpl 
    
    if (not pte.present) then
        return make_error_code(false, w, bypass_cpl)
    end

    if (effective_cpl == 3 and not pte.user) then
        return make_error_code(true, w, bypass_cpl)
    end
    
    if (w and not pte.writable) then
        return make_error_code(true, w, bypass_cpl)
    end
    
    --// 4 KiB boundry crossed?
    const last_byte = address + width - 1
    if (bit32.band(last_byte, ENTRY_BASE_MASK) > bit32.band(address, ENTRY_BASE_MASK)) then
        const bytes_in_other = bit32.band(last_byte, 0xFFF) + 1
        const next_page_base = bit32.band(last_byte, ENTRY_BASE_MASK)
        const dir = bit32.rshift(next_page_base, 22)
        const tab = bit32.extract(next_page_base, 12, 10)

        return validate_access(next_page_base, bytes_in_other, w, bypass_cpl, get_pte(dir, tab))
    end

    return nil
end

function module.read_u8(address: number, bypass_cpl: boolean): number?
    if (not paged) then
        return phys_accessors.read_u8(address)
    end
    
    const dir = bit32.rshift(address, 22)
    const tab = bit32.extract(address, 12, 10)
    const offset = bit32.band(address, 0xFFF)
    
    --// Page boundry crossing impossible
    const pte = get_pte(dir, tab)
    const phys_address = pte.base + offset

    const error_code = validate_access(address, UINT8_S, false, bypass_cpl, pte)
    if (error_code) then 
        fault.throw({
            vector = "PF",
            code = error_code
        })

        return nil
    end
    
    return phys_accessors.read_u8(phys_address)
end

function module.update_cr3(new: number): ()
    cr3_base = bit32.band(new, ENTRY_BASE_MASK)
end

function module.reset(accessors: mem_types.PhysAccessor): ()
    paged = false
    phys_accessors = accessors
    cr3_base = 0
    
    table.clear(pd_cache)
    table.clear(pt_cache)
end

return module