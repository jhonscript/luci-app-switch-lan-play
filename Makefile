include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-switch-lan-play
PKG_VERSION=0.0.3
PKG_RELEASE:=1

PKG_BUILD_DIR:=$(BUILD_DIR)/$(PKG_NAME)

include $(INCLUDE_DIR)/package.mk

define Package/luci-app-switch-lan-play
	SECTION:=luci
	CATEGORY:=LuCI
	SUBMENU:=3. Applications
	DEPENDS:= +switch-lan-play +luci-lib-json +conntrack +ip-full
	TITLE:=luci-app-switch-lan-play
	PKGARCH:=all
endef

define Package/luci-app-switch-lan-play/description
	 LuCI web-interface for Switch Lan Play Client.
	 Supports multiple instances and per-instance "Egress WAN" binding, so
	 instances on different WANs reach the relay from different public IPs
	 (multi-WAN, mwan3 not required).
endef

define Package/luci-app-switch-lan-play/conffiles
/etc/config/switchlanplay
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	$(CP) ./* $(PKG_BUILD_DIR)/
endef

define Build/Compile
endef

define Package/luci-app-switch-lan-play/install
	$(INSTALL_DIR) $(1)/etc/config
	$(INSTALL_CONF) ./files/root/etc/config/switchlanplay $(1)/etc/config/switchlanplay

	$(INSTALL_DIR) $(1)/etc
	$(INSTALL_CONF) ./files/root/etc/switchlanplay_list.json $(1)/etc/switchlanplay_list.json

	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) ./files/root/etc/init.d/switchlanplay $(1)/etc/init.d/switchlanplay
	$(INSTALL_BIN) ./files/root/etc/init.d/slp-egress $(1)/etc/init.d/slp-egress

	$(INSTALL_DIR) $(1)/usr/libexec
	$(INSTALL_BIN) ./files/root/usr/libexec/slp-egress-bind $(1)/usr/libexec/slp-egress-bind

	$(INSTALL_DIR) $(1)/usr/lib/lua/luci/model/cbi
	$(INSTALL_DATA) ./files/root/usr/lib/lua/luci/model/cbi/switchlanplay.lua $(1)/usr/lib/lua/luci/model/cbi/switchlanplay.lua

	$(INSTALL_DIR) $(1)/usr/lib/lua/luci/controller
	$(INSTALL_DATA) ./files/root/usr/lib/lua/luci/controller/switchlanplay.lua $(1)/usr/lib/lua/luci/controller/switchlanplay.lua
endef

define Package/luci-app-switch-lan-play/postinst
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] || {
	/etc/init.d/slp-egress enable >/dev/null 2>&1
	/etc/init.d/slp-egress start >/dev/null 2>&1
	/etc/init.d/switchlanplay enable >/dev/null 2>&1
	rm -f /tmp/luci-indexcache /tmp/luci-modulecache/* 2>/dev/null
}
exit 0
endef

define Package/luci-app-switch-lan-play/prerm
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] || {
	/etc/init.d/slp-egress stop >/dev/null 2>&1
	/etc/init.d/slp-egress disable >/dev/null 2>&1
	/etc/init.d/switchlanplay stop >/dev/null 2>&1
	/etc/init.d/switchlanplay disable >/dev/null 2>&1
}
exit 0
endef

$(eval $(call BuildPackage,luci-app-switch-lan-play))
