--!strict
const module = {}

function module.deep_copy<T>(source: T & {}): T
    const copy = table.clone(source)

    for k, v in pairs(source) do
        if (typeof(v) == "table") then
            copy[k] = module.deep_copy(v)
        end
    end

    return copy
end

function module.copy_into<T>(source: T & {}, dest: T & {})
    for k, v in pairs(source) do
        if (typeof(v) == "table") then
            if (typeof(dest[k]) ~= "table") then dest[k] = {} end
            module.copy_into(v, dest[k])
        else
            dest[k] = v
        end
    end
end

return module