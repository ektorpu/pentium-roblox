--!strict
--!native
const reg_types = require("../../registers/reg_types")
const segment_types = require("./segment_types")

const segments: {reg_types.Segment} = {"CS", "DS", "ES", "FS", "GS", "SS"}

const default_segment_cache: segment_types.SegmentCache = {
    base = 0,
    dpl = 3,
    limit = 0xFFFF
}

return {
    segments = segments,
    default_segment_cache = default_segment_cache
}