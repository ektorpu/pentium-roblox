--!strict

export type FaultType = "SS" | "GP"

export type Fault = {
    vector: FaultType,
    code: number?
}

return nil