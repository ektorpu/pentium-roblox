--!strict

export type FaultType = "SS" | "GP"

export type Fault = {
    read vector: FaultType,
    read code: number?
}

return nil