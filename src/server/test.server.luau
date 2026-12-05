--!strict
const pentium = require("@game/ReplicatedStorage/pentium")

pentium.reset({
    memory = {
        memory_size = 0xFFFFFFF,
        randomize_mem = false
    }
})

const segmentation = require(
    "@game/ReplicatedStorage/pentium/core/memory/segmentation"
)

print(segmentation.validate_real(0xFFFF, "SS", 1))
print(segmentation.validate_real(0xFFFF, "SS", 2))
print(segmentation.validate_real(0xFFFF, "DS", 2))