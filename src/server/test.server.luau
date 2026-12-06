--!strict
const pentium = require("@game/ReplicatedStorage/pentium")
const memory = require("@game/ReplicatedStorage/pentium/core/memory")
const segmentation = require("@game/ReplicatedStorage/pentium/core/memory/segmentation")

pentium.reset({
    memory = {
        memory_size = 0xFFFFFFF,
        randomize_mem = false
    }
})

const ds_cache = segmentation.get_seg_cache("DS")
ds_cache.writable = true

memory.write_u8(0, "DS", 123)