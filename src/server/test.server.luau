--!strict
--!native
const registers = require("@game/ReplicatedStorage/pentium/core/registers")
const speedtest = require("@game/ReplicatedStorage/utils/speedtest")

const function read()
    registers.read("EAX")
end

print(speedtest.format_hz(speedtest.run(read)))