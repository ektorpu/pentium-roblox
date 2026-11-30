--!strict
const registers = require("@game/ReplicatedStorage/pentium/core/registers")

registers.set("AL", 0xFFFFFFFF)
print(registers.dump())