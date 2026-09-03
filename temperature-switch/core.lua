local ds18b20 = require("ds18b20")
local tm1637 = require("tm1637")

local DS18B20_PIN = 1
local MAX_FILE = 4096
local cur_file = "data1.txt"

local switch_on = 0
local on_acc = 0
local temp_acc = 0
local cyc_cnt = 0
local store_cd_cyc = 60 / measure_cd_sec * store_cd_min

tm1637.init(5, 6)
tm1637.set_brightness(4)
tm1637.write_string("____")
ds18b20.init(DS18B20_PIN)

local function save_data()
	print("Heap = "..node.heap())
    local file_stat = file.stat(cur_file)
    local size = file_stat and file_stat.size or 0
    
    if size >= MAX_FILE then
        cur_file = (cur_file == "data1.txt") and "data2.txt" or "data1.txt"
        
    	file_stat = file.stat(cur_file)
    	size = file_stat and file_stat.size or 0
        if size >= MAX_FILE and file.open(cur_file, "w") then
            file.write("") 
            file.close()
        end
    end
    
    if file.open(cur_file, "a+") then
		local str = string.format("%.1f",temp_acc) .. "," .. string.format("%d",on_acc*100) .. "\n"
		print(str)
        file.write(str)
        file.close()
    end
end

local seed = 123
function random(min, max)
    seed = (1664525 * seed + 1013904223) % 4294967296
    local normalized = seed / 4294967296
    return math.floor(min + normalized * (max - min + 1))
end

local function measure_cycle()
	ds18b20.measure(DS18B20_PIN, function (temp)
		temp = random(100,300)/10
		if temp ~= nil then
			if temp > max then
				switch_on = 0
			elseif temp < min then
				switch_on = 1
			end

			temp_acc = temp_acc + temp / store_cd_cyc
			tm1637.write_string(string.format("%02.1f",temp)..(switch_on > 0 and "H" or "_"))
		else
			tm1637.write_string("Err_")
			print("ds18b20 error")
			switch_on = 0
		end

		tm1637.set_brightness(switch_on and 4 or 2)

		cyc_cnt = cyc_cnt + 1
		on_acc = on_acc + switch_on / store_cd_cyc

		if cyc_cnt >= store_cd_cyc then
			save_data()
			cyc_cnt = 0
            temp_acc = 0
            on_acc = 0
		end
	end)
end

return {
	measure_cycle = measure_cycle
}
