dofile("server.lua")

min = 10
max = 20

measure_cd_sec = 10
store_cd_min = 10

local core = require("core")

tmr.create():alarm(measure_cd_sec * 1000, tmr.ALARM_AUTO, function()
	core.measure_cycle()
end)
