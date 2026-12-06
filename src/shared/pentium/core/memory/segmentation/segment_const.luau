--!strict
--!native
const reg_types = require("../../registers/reg_types")
const segment_types = require("./segment_types")

const segments: {reg_types.Segment} = {"CS", "DS", "ES", "FS", "GS", "SS"}

const default_segment_cache: segment_types.SegmentCache = {
    executable = false,
    
    base = 0,
    dpl = 3,
    limit = 0xFFFF,
    expands_down = false,
    faults = false,
    readable = true,
    writable = true,
    conforming = false,
    big = false
}

return {
    segments = segments,
    default_segment_cache = default_segment_cache
}