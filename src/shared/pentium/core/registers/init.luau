--!strict
--!native
const module = {}

const reg_types = require("@self/reg_types")
const regfile_conf = require("@self/regfile_conf")
const types = require("@self/reg_types")
const execution_context = require("./execution_context")

const regfile = buffer.create(regfile_conf.regfile_size)
const register_configs = regfile_conf.registers
const state = execution_context.state

--// True signifies successful write
function module.set(register: types.Register, value: number): boolean
    const config = register_configs[register]
    const can_update = config.can_update

    if (state.protected and can_update) then
        if (not can_update(value)) then return false end
    end
    
    buffer.writebits(regfile, config.offset, config.width, value)
    return true
end

--// Nil signifies failed read
function module.read(register: types.Register): number?
    const config = register_configs[register]
    const can_read = config.can_read

    if (state.protected and can_read) then
        if (not can_read()) then return nil end
    end

    return buffer.readbits(regfile, config.offset, config.width)
end

function module.dump(): reg_types.RegisterDump
    const registers: reg_types.RegisterDump = {}
    
    for name, config in pairs(register_configs) do
        registers[name] = buffer.readbits(regfile, config.offset, config.width)
    end

    return registers
end

function module.reset(): ()
    buffer.fill(regfile, 0, 0)
end

return module