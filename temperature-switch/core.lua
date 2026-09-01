local ds18b20 = require("ds18b20")
local DS18B20_PIN = 5

local switch_on = 0
local on_acc = 0
local temp_acc = 0
local cyc_cnt = 0
local store_cd_cyc = 60 / measure_cd_sec * store_cd_min

ds18b20.init(DS18B20_PIN)

local function save_data()
	print("Heap = "..node.heap())
end

local function measure_cycle()
	ds18b20.measure(DS18B20_PIN, function (temp) 
		if temp ~= nil then
			if temp > max then
				switch_on = 0
			elseif temp < min then
				switch_on = 1
			end

			temp_acc = temp_acc + temp / store_cd_cyc
		else
			print("ds18b20 error")
			switch_on = 0
		end

		cyc_cnt = cyc_cnt + 1
		on_acc = on_acc + switch_on

		if cyc_cnt >= store_cd_cyc then
			save_data()
			cyc_cnt = 0
		end
	end)
end

return {
	measure_cycle = measure_cycle
}
