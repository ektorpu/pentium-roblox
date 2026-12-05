--!strict
--!native
const module = {}

const fault_types = require("@self/fault_types")

function module.throw(fault: fault_types.Fault): ()
    --// TODO actual faults, real doesn't push
    warn("Fault!")
    error(fault)
end

return module