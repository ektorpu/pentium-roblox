--!strict
--!native
const module = {}

const segmentation_const = require("@self/segment_const")
const segment_types = require("@self/segment_types")
const segmentation_types = require("@self/segment_types")
const fault_types = require("../fault/fault_types")
const reg_types = require("../registers/reg_types")

const system_segment_cache: segmentation_types.SystemSegmentCache = {}

function module.get_seg_cache(segment: reg_types.Segment): segment_types.SegmentCache
    return system_segment_cache[segment]
end

function module.translate_segmented(address: number, segment: reg_types.Segment): number
    return system_segment_cache[segment].base + address
end

function module.validate_access(address: number, segment: reg_types.Segment, access_width: number, r: boolean, w: boolean, f: boolean): fault_types.Fault?
    const segment_cache = system_segment_cache[segment]
    if (segment_cache.faults) then
        return {code = 0, vector = "GP"}
    end
    
    const last_byte = address + access_width - 1
    const effective_vector: fault_types.FaultType = if (segment == "SS") then "SS" else "GP"

    if (
        (r and not segment_cache.readable) or
        (w and not segment_cache.writable) or
        (f and not segment_cache.executable)
    ) then
        return {vector = effective_vector, code = 0}
    end
    
    if (segment_cache.expands_down) then
        const upper_bound = if (segment_cache.big) then 0xFFFFFFFF else 0xFFFF
        if (address <= segment_cache.limit or last_byte > upper_bound) then
            return {vector = effective_vector, code = 0}
        end
    else
        if (last_byte > segment_cache.limit) then
            return {vector = effective_vector, code = 0}
        end
    end
    
    return nil
end

function module.read_segment(address: number): segment_types.SegmentCache
    
end

function module.reset(): ()
    for _, segment in segmentation_const.segments do
        system_segment_cache[segment] = table.clone(segmentation_const.default_segment_cache)
    end
    
    const cs_cache = system_segment_cache.CS
    cs_cache.base = 0xFFFF0000
    cs_cache.executable = true
end

return module