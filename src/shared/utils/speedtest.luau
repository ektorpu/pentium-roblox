--!strict
--!native
const module = {}

const iter_count = 1e6

function module.run(callback: (...any) -> ()): number
    const start_time = os.clock()

    for i = 1, iter_count do
        callback()
    end
    
    const end_time = os.clock()
    return iter_count / (end_time - start_time)
end

function module.format_hz(hz: number): string
    return string.format("%.2f MHz", hz / 1e6)
end

return module