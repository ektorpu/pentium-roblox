--!strict
--!native
const module = {}

const regfile_conf = require("@self/regfile_conf")
const types = require("@self/reg_types")
const state_manager = require("./state_manager")

const regfile = buffer.create(regfile_conf.regfile_size)
const register_configs = regfile_conf.registers
const state = state_manager.state

--// True signifies successful write
function module.set(register: types.Register, value: number): boolean
    const config = register_configs[register]
    const can_update = config.can_update

    if (state.effective_protected and can_update) then
        if (not can_update(value)) then return false end
    end
    
    buffer.writebits(regfile, config.offset, config.width, value)
    return true
end

--// Nil signifies failed read
function module.read(register: types.Register): number?
    const config = register_configs[register]
    const can_read = config.can_read

    if (state.effective_protected and can_read) then
        if (not can_read()) then return nil end
    end

    return buffer.readbits(regfile, config.offset, config.width)
end

function module.dump()
    const registers: {[types.Register]: number} = {}
    
    for name, config in pairs(register_configs) do
        registers[name] = buffer.readbits(regfile, config.offset, config.width)
    end

    return registers
end

function module.reset()
    buffer.fill(regfile, 0, 0)
end

return module