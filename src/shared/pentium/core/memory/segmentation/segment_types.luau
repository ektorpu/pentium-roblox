--!strict

const reg_types = require("../../registers/reg_types")

export type SegmentCache = {
    base: number,
    dpl: number,
    limit: number
    --// TODO spec
}

export type SystemSegmentCache = {
    [reg_types.Segment]: SegmentCache
}

return nil