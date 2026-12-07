--!strict

export type FaultType = "SS" | "GP" | "PF"

export type Fault = {
    read vector: FaultType,
    read code: number?
}

return nil