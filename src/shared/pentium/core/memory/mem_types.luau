--!strict

const reg_types = require("../registers/reg_types")

export type ResetConf = {
    memory_size: number,
    randomize_mem: boolean
}

type Reader = (address: number) -> number
type Writer = (address: number, value: number) -> boolean

export type PhysAccessor = {
    read read_u8: Reader,
    read read_u16: Reader,
    read read_u32: Reader,
    read write_u8: Writer,
    read write_u16: Writer,
    read write_u32: Writer,
}

return nil