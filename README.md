# Luci-app-switch-lan-play
@skylovebeauty


此工具用于Openwrt 下 [Switch-lan-play](https://github.com/spacemeowx2/switch-lan-play) 工具的 Luci 界面

![snapshot](./snapshot/1.jpg)

## Features

- **Multiple instances.** Run several `lan-play` clients at once (each on its own
  sniff interface / relay). Devices on different instances can play together.
- **Per-instance Egress WAN.** Optionally send an instance's relay traffic out a
  specific WAN, so instances on different WANs reach the relay from different
  public IPs. Works with any number of WANs; **mwan3 is not required** (a private
  routing table is built automatically from the chosen WAN's gateway).
- **Broadcast option.** Exposes lan-play's `--broadcast` flag per instance.
- **Reliable service status.** The LuCI status reflects the running state on each
  page load.

### How the Egress WAN binding works

lan-play uses an unconnected UDP relay socket, so its egress is pinned with a
source-port `ip rule` routed through a per-WAN table. This is handled by a small
separate service, **`slp-egress`** (`/usr/libexec/slp-egress-bind`), which runs
independently of the `switchlanplay` service and re-applies the binding
automatically whenever a daemon restarts (its source port changes). Keeping it out
of the `switchlanplay` init is intentional — running it there would block procd /
LuCI "Save & Apply".

Requires `conntrack` and `ip-full` (pulled in automatically by the package).


**更新日志:**

并没有什么更新，只是学会用 git 和 markdown

上传了第一版本的可用代码

**注意事项:**

需要预先安装 [switch-lan-play](https://github.com/spacemeowx2/switch-lan-play) 和  **luci-lib-json**

# 如何应用

## 1. 编译安装方式
方法与编译 Openwrt 下的 Luci 其他插件类似


在 SDK 目录下 

```
#下载本项目
git clone  https://github.com/skylovebeauty/luci-app-switch-lan-play.git   ./package/luci-app-switch-lan-play

#确保菜单里选中了本插件
make menuconfig 

#进行编译
make ./package/luci-app-switch-lan-play/compile #e2500d==  

##拷贝并安装生成的 luci-app-switch-lan-play-xxx<版本号>.ipk 到Openwrt路由器的/tmp目录
opkg install /tmp/luci-app-switch-lan-play-xxx<版本号>.ipk  #执行安装
```

## 2. 手工安装方式

将 files 目录作为 根目录 参照，将各个文件复制到对应各个目录即可
例如:
```
cp  ./files/root/usr/lib/lua/luci/controller/switchlanplay.lua    /usr/lib/lua/luci/controller/switchlanplay.lua
cp  .//files/root/etc/init.d/switchlanplay   /etc/init.d/switchlanplay 
...
```

注意 init.d 目录下的脚本需要给予 可执行权限，即 chmod +x  <文件名>
```
chmod +x /etc/init.d/switchlanplay
```

For the **Egress WAN** feature, also copy the egress service and its helper, mark
them executable, and enable the service (requires the `conntrack` and `ip-full`
packages):
```
cp ./files/root/etc/init.d/slp-egress        /etc/init.d/slp-egress
cp ./files/root/usr/libexec/slp-egress-bind  /usr/libexec/slp-egress-bind
chmod +x /etc/init.d/slp-egress /usr/libexec/slp-egress-bind
/etc/init.d/slp-egress enable
/etc/init.d/slp-egress start
```
