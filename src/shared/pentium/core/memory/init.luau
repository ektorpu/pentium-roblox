--!strict
--!native
const module = {}

const mem_types = require("@self/mem_types")

local memory: buffer

function module.reset(reset_conf: mem_types.ResetConf)
    memory = buffer.create(reset_conf.memory_size)

    if (reset_conf.randomize_mem) then
        for i = 0, reset_conf.memory_size - 1 do
            buffer.writeu8(memory, i, math.random(0, 255))
        end
    end
end

return module