--!strict
--!native
const module = {}

const reset_state = require("@self/reset_state")

module.state = table.clone(reset_state)

function module.reset(): ()
    const state = module.state

    for k, v in pairs(reset_state :: {[string]: boolean}) do
        (state :: {[string]: boolean})[k] = v
    end
end

return module 