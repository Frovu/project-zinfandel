wifi.setmode(wifi.SOFTAP)
wifi.ap.config({ssid = "zinfandel/temp1"})
wifi.ap.setip({
    ip="192.168.1.1",
    netmask="255.255.255.0",
    gateway="192.168.1.1"
})
print("\nCurrent SoftAP configuration:")
for k,v in pairs(wifi.ap.getconfig(true)) do
	print("  "..k.." :",v)
end
print("  IP:", wifi.ap.getip())

server = net.createServer(net.TCP, 5)
server:listen(80, function(conn)
	conn:on("receive", function(sck, data) receiver(sck, data, cb) end)
end)
local port, ip = server:getaddr()
print("Listening to "..ip..":"..port)

function receiver(sck, data, callback)
	sck:on("sent", function(conn) conn:close() end)

	local msg = ""
	if string.find(data, "^POST") then
		print("http post/?")
		local body = data:match("\n[^\n]*$")
		local nmin = tonumber(body:match("min=([^\&]+)"))
		local nmax = tonumber(body:match("max=([^\&]+)"))
		if nmin and nmax then
			min = nmin
			max = nmax
			msg = "Settings updated!"
		else
			sck:send("bad request")
			return
		end
	else
		print("http get/")
	end

	local html = ""

	if file.open("index.html", "r") then
		html = file.read(4096)
		file.close()
	else
		sck:send("can't read html")
		return
	end

	local si, idx = string.find(html, "<script>")
	sck:send(html:sub(1, idx+1):gsub("$msg", msg):gsub("$min", tostring(min)):gsub("$max", tostring(max)))

	send_data(sck, 1, function (lsck)
		send_data(lsck, 2, function (lsck)
			lsck:send(html:sub(idx+1):gsub("$min", tostring(min)):gsub("$max", tostring(max)))
			lsck:on("sent", function (lsck) lsck:close() end)
		end)
	end)
end

function send_data(sck, i, cb)
	print("heap = "..node.heap())
	local done = false
	sck:send("let d"..i.." = `")
	if file.open("data"..i..".txt", "r") then
		sck:on("sent", function(lsck)
			if done then return end
			local chunk = file.read(512)
			if chunk then
				lsck:send(chunk)
			else
				done = true
				lsck:send("`;\n")
				cb(lsck)
			end
		end)
	else
		sck:send("`;\n")
		cb(sck)
	end
end
