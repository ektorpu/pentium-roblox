--!strict
--!native
const fault_types = require("./fault_types")

const vector_map: {[fault_types.FaultType]: number} = {
    GP = 13,
    SS = 12
}

return {
    vector_map = vector_map
}