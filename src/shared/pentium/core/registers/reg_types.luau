--!strict

export type RegisterConfig = {
    read offset: number,
    read width: number,

    read can_update: ((new: number) -> boolean)?,
    read can_read: (() -> boolean)?
}

export type GeneralRegister = 
    "EAX" | "AX" | "AL" | "AH" |
    "EBX" | "BX" | "BL" | "BH" |
    "ECX" | "CX" | "CL" | "CH" |
    "EDX" | "DX" | "DL" | "DH"

export type Segment = "SS" | "DS" | "CS" | "FS" | "GS" | "ES"

export type ControlRegister = "CR3"

export type Register = Segment | GeneralRegister | ControlRegister

export type RegisterDump = {[Register]: number}

return nil