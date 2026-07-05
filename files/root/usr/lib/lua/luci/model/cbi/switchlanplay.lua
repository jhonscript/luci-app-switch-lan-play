-- Copyright 2008 Steven Barth <steven@midlink.org>
-- Copyright 2008 Jo-Philipp Wich <jow@openwrt.org>
-- Licensed to the public under the Apache License 2.0.

local fs  = require "nixio.fs" 
local sys = require "luci.sys"
local m, s, p

-- Live service status, recomputed from pidof on every page load.
local function status_msg()
    local out = luci.sys.exec("pidof lan-play | wc -w")
    local n = tonumber((out or ""):match("%d+")) or 0
    if n > 0 then
        return "<span style=\"color:green;font-weight:bold\">" .. translate("Running") .. "</span> (" .. n .. " " .. translate("instance(s)") .. ")"
    end
    return "<span style=\"color:red;font-weight:bold\">" .. translate("Stopped") .. "</span>"
end

local base_desc = translatef("Play local wireless Switch games over the Internet.") .. "<br /><br />" .. translate("Each instance creates a separate tunnel client. Devices on different instances can play together.")

m = Map("switchlanplay", translate("Switch LAN Play"),
	base_desc .. "<br /><br />" .. translate("Service status:") .. " - " .. status_msg())

s = m:section(TypedSection, "switch-lan-play", translate("Instances"))
s.addremove = true
s.anonymous = true
s.template = "cbi/tblsection"
s.description = translate("Egress WAN (optional): send this instance's relay traffic out of a specific WAN, so instances on different WANs reach the relay from different public IPs. Works with any number of WANs; mwan3 not required. Leave empty for default routing.")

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

bc = s:option(Flag, "broadcast", translate("Broadcast"))
    bc.rmempty = false
    bc.width = "10%"

eg = s:option(ListValue, "egress_interface", translate("Egress WAN"))
    eg.rmempty = true
    eg.width = "20%"
    eg:value("", translate("default"))
    for k, v in ipairs(luci.sys.net.devices()) do
        if v ~= "lo" then
            eg:value(v)
        end
    end

function m.on_after_commit(self)
    -- Restart the service after UCI commits all changes. The status line above
    -- is recomputed from pidof on each page load, so it reflects the new state
    -- on the next render.
    luci.sys.call("/etc/init.d/switchlanplay restart >/dev/null 2>&1")
end

return m
