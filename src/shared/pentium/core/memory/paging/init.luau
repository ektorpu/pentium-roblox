--!strict
--!native
const module = {}

module.paged = false

function module.reset(): ()
    module.paged = false
end

return module