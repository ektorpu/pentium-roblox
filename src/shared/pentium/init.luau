--!strict
--!native
const module = {}

const execution_context = require("@self/core/execution_context")
const memory = require("@self/core/memory")
const registers = require("@self/core/registers")
const types = require("@self/pentium_types")

function module.reset(reset_conf: types.ResetConfig): ()
    registers.reset()
    execution_context.reset()
    memory.reset(reset_conf.memory)
end

return module