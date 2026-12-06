--!strict
--!native
const module = {}

const fault_types = require("@self/fault_types")

local delivering = false

--// TODO implement exception classes
function module.throw(fault: fault_types.Fault): ()
    if (delivering) then
        error("Double fault!")
    end
    delivering = true
    
    --// TODO actual faults, real doesn't push
    warn("Fault!")
    error(fault)

    --// delivering = false
end

return module