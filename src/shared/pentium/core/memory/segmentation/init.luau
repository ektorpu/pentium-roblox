--!strict
--!native
const module = {}

const segmentation_const = require("@self/segment_const")
const segmentation_types = require("@self/segment_types")
const fault_types = require("../fault/fault_types")
const registers = require("../registers")
const reg_types = require("../registers/reg_types")

const system_segment_cache: segmentation_types.SystemSegmentCache = {}

function module.resolve_segmented_real(address: number, segment: reg_types.Segment): number
    return bit32.lshift(registers.read(segment) :: number, 4) + address
end

function module.validate_real(address: number, segment: reg_types.Segment, access_width: number): fault_types.Fault?
    if (address + access_width - 1 <= system_segment_cache[segment].limit) then return nil end

    return {
        vector = if (segment == "SS") then "SS" else "GP"
    }
end

function module.reset(): ()
    for _, segment in segmentation_const.segments do
        system_segment_cache[segment] = table.clone(segmentation_const.default_segment_cache)
    end
end

return module