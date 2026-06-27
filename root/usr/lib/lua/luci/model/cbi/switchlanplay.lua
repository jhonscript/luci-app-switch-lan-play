-- Copyright 2008 Steven Barth <steven@midlink.org>
-- Copyright 2008 Jo-Philipp Wich <jow@openwrt.org>
-- Licensed to the public under the Apache License 2.0.

local fs  = require "nixio.fs" 
local sys = require "luci.sys"
local m, s, p

local play_on = (luci.sys.call("pidof lan-play > /dev/null"))==0

local state_msg = " "

if play_on then
    local now_count = io.popen("pidof lan-play | wc -w")
    local count_info = now_count:read("*all"):gsub("%s+", "")
    now_count:close()
    state_msg="<span style=\"color:green;font-weight:bold\">" .. translate("Running") .. "</span>"  .. " (" .. count_info .. " " .. translate("instance(s)") .. ")"
else
    state_msg="<span style=\"color:red;font-weight:bold\">" .. translate("Stopped")  .. "</span>"
end

m = Map("switchlanplay", translate("Switch LAN Play"),
	translatef("Play local wireless Switch games over the Internet.") .. "<br /><br />" .. translate("Service status:") .. " - " .. state_msg .. "<br /><br />" .. translate("Each instance creates a separate tunnel client. Devices on different instances can play together."))

s = m:section(TypedSection, "switch-lan-play", translate("Instances"))
s.addremove = true
s.anonymous = true
s.template = "cbi/tblsection"

e = s:option(Flag, "enable", translate("Enabled"))
e.rmempty  = false
e.width = "10%"

ifname = s:option(ListValue, "ifname", translate("Interface"))
ifname.width = "25%"

ifname:value("all", translate("All Interfaces"))
for k, v in ipairs(luci.sys.net.devices()) do
    if v ~= "lo" then
        ifname:value(v)
    end
end

relay_server_host = s:option(Value, "relay_server_host", translate("Server Host"))
    relay_server_host.datatype="host"
    relay_server_host.default="127.0.0.1"
    relay_server_host.rmempty=false
    relay_server_host.width = "25%"

relay_server_port = s:option(Value, "relay_server_port", translate("Port"))
    relay_server_port.datatype="port"
    relay_server_port.default="11451"
    relay_server_port.rmempty=false
    relay_server_port.width = "10%"

p = s:option(Value, "pmtu", translate("PMTU"))
    p.datatype="uinteger"
    p.default="0"
    p.width = "10%"

function m.on_after_commit(self)
    luci.sys.call("/etc/init.d/switchlanplay restart >/dev/null 2>&1")
end

return m
