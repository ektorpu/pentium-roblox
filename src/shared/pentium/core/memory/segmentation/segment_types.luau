--!strict

const reg_types = require("../../registers/reg_types")

export type SegmentCache = {
    executable: boolean,
    
    base: number,
    dpl: number,
    limit: number,
    big: boolean,
    conforming: boolean,
    expands_down: boolean,
    readable: boolean,
    writable: boolean,
    --// Granularity is irrelevant, encoded in lim
    
    faults: boolean, --// Whether to throw on use (null sel)
}

export type SystemSegmentCache = {
    [reg_types.Segment]: SegmentCache
}

return nil