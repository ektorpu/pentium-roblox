--!strict
--!native
const module = {}

module.state = {
    effective_protected = false, --// Accounts for VM86 execution
    smm = false, --// System mngmt mode
}

function module.reset()
    
end

return module