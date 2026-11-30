--!strict
--!native
const module = {}

const reset_state = require("@self/reset_state")
const tables = require("../../utils/tables")

module.state = tables.deep_copy(reset_state)

function module.reset()
    tables.copy_into(reset_state, module.state)
end

return module