dofile("server.lua")

min = 13
max = 15

measure_cd_sec = 5
store_cd_min = 1

local core = require("core")

tmr.create():alarm(measure_cd_sec * 1000, tmr.ALARM_AUTO, function()
	core.measure_cycle()
end)
