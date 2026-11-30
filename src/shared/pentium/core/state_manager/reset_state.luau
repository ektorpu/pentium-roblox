--!strict
--!native

--// Doubles as the reset state template
const reset_state = {
    effective_protected = false, --// Accounts for protected mode and v86 mode
    smm = false, --// System mgmt mode
}

return reset_state