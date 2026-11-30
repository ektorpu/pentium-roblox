--!strict
--!native
const module = {}

const memory = require("@self/core/memory")
const registers = require("@self/core/registers")
const state_manager = require("@self/core/state_manager")
const types = require("@self/pentium_types")

function module.reset(reset_conf: types.ResetConfig)
    registers.reset()
    state_manager.reset()
    memory.reset(reset_conf.memory)
end

return module