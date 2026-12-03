# FastCat Router · OpenWrt 命令行验证版

在 OpenWrt 路由器的 SSH 终端执行 `uname -m`，按结果选包。压缩包中的程序是 Linux ELF，Apple Silicon Mac 虽然也是 ARM64，但 macOS 需要 Mach-O 程序。

| `uname -m` | 压缩包 |
| --- | --- |
| `x86_64` | `fastcat-router-openwrt-x86_64.tar.gz` |
| `aarch64` | `fastcat-router-openwrt-aarch64.tar.gz` |

上传并解压后，在路由器的解压目录检查程序：

```sh
./fastcat-router -h
./fastcat-router-core -v
```

先在路由器执行 `df -h /tmp /overlay`。上传到 `/tmp` 再解压会同时占用压缩包和解压文件的空间。也可以从 Mac 将压缩包直接流式解压到路由器已挂载、有足够空间的磁盘：

```sh
ssh root@192.168.1.1 'cd /mnt/usb && tar -xzf -' < ./fastcat-router-openwrt-aarch64.tar.gz
```

按实际挂载点调整 `/mnt/usb`。解压失败后应清除该次解压创建的不完整目录，再重新解压。

## 登录并拉取订阅

将 FastCat 的 FCboard HTTPS API 基址（包含 API 前缀）和账号邮箱填入命令。路由器需要可用的系统 CA 证书。将订阅解密密钥按 Key ID 保存在权限为 `0600` 的 JSON 文件中，并将它放在程序目录的 `keys.json`。

```sh
./fastcat-router -api 'https://你的面板域名/api/v1' -email '你的登录邮箱' \
  -keys "$PWD/keys.json" -core "$PWD/fastcat-router-core" -dir "$PWD/state" login
```

现有部署使用 HTTP 时，可添加 `-allow-http`。该参数同时适用于登录 API 和面板返回的订阅 URL。HTTP 会以明文传输密码或令牌，订阅正文仍要求 FastCat 加密格式。

如果面板返回的订阅主机不稳定，可以传入 `-subscription-origin https://已确认提供订阅服务的域名`。Router 会使用指定的协议、主机和端口，保留面板返回的订阅路径和令牌。

在终端提示时输入密码。程序会登录、获取订阅地址、下载加密订阅、解密并校验。成功后生成 `state/candidate.yaml`。密码和账号会话只用于本次命令。重新运行可再次拉取。

如果有真实加密订阅响应，再执行下面的命令。将两个 `/path/to/` 路径换成路由器上实际文件的位置。密钥文件是按 Key ID 索引的 JSON，权限设为 `0600`。

```sh
./fastcat-router -core "$PWD/fastcat-router-core" -dir "$PWD/state" -keys /path/to/keys.json stage < /path/to/encrypted.json
```

成功时生成 `state/candidate.yaml`。候选文件含节点凭据，请保留文件的私有权限。以上是独立的命令行验证流程。LuCI 和系统服务的安装流程见下文。

## 从源码构建

在 FastCatAPP 目录执行 `router/scripts/build-openwrt.sh amd64` 或 `router/scripts/build-openwrt.sh arm64`。产物位于 `router/out/openwrt/`。

## 路由器系统服务

`openwrt/files` 包含已用于 ARM64 真机验证的 `procd` 启动脚本和监管程序。启动前需有与固件匹配的 `kmod-tun`、`firewall4` 和一个运行中的 `dnsmasq` 实例，并将已验证的透明代理配置安装为 `/etc/fastcat-router/runtime.yaml`。使用 APK 安装时，内核和规则数据由软件包提供。配置目录应仅允许 root 访问。

```sh
/etc/init.d/fastcat-router start
/etc/init.d/fastcat-router enable
/etc/init.d/fastcat-router stop
```

开机时从持久存储解压内核。内核退出时，监管程序移除本服务占用的 nftables 表和策略路由，恢复原来的 dnsmasq 转发，procd 随后尝试重启代理。此入口面向已准备配置的路由器。

## OpenWrt 25.12 APK 预览版

按 `apk --print-arch` 选择一个 APK。每个包都包含后台服务、代理内核、规则数据和
LuCI 管理界面。当前构建面向 `aarch64_cortex-a53` 和 `x86_64`。预览包未签名，
请使用可信来源提供的文件。

首次安装（以 `aarch64_cortex-a53` 为例）：

```sh
apk add --allow-untrusted ./fastcat-router-0.1.0-r6-aarch64_cortex-a53.apk
```

从核心包与 LuCI 包分开安装的旧版本升级时，把旧 LuCI 包名一起传给 APK。
这样可以解除旧文件的版本锁定，并由合并包接管。账号、订阅和策略配置都在
`/etc/fastcat-router/`，升级包不会覆盖这些文件。

```sh
apk add --allow-untrusted ./fastcat-router-0.1.0-r6-aarch64_cortex-a53.apk luci-app-fastcat-router
```

升级后，若代理正在运行，执行 `/etc/init.d/fastcat-router restart` 使其加载新版。
重启代理期间，LAN 代理连接会短暂中断。

首次安装后，网页登录前需要放好订阅解密密钥。也可用 SSH 完成初始化：

```sh
umask 077
mkdir -p /etc/fastcat-router
# 放入权限为 0600 的 /etc/fastcat-router/keys.json，再执行：
fastcat-router-setup 'https://面板或设备网关/api/v1' '账号邮箱'
/etc/init.d/fastcat-router start
/etc/init.d/fastcat-router enable
/etc/init.d/fastcat-router-sync start
/etc/init.d/fastcat-router-sync enable
```

LuCI 的 **服务 → FastCat Router** 提供代理启停、套餐和订阅同步。安装合并包并放好解密密钥后，可通过 HTTPS 打开 LuCI，在「账号」卡片登录。填写平台 API（含
`/api/v1`）、邮箱和密码。需要切换账号时先停止代理。密码只用于认证。会话保存在仅 root 可读的
`/etc/fastcat-router/session.json`。使用支持设备授权的网关登录时，路由器会带稳定
设备 ID 注册，并周期性上报心跳。直接登录 FCboard 业务 API 时仍可同步订阅和查询套餐。

手动执行 `/usr/libexec/fastcat-router-sync` 可立即同步。网络策略取自本地配置，节点和
规则来自订阅。新配置经校验后才切换，代理连通检查失败时恢复旧配置。定时服务每小时
同步订阅，设备网关会话每 5 分钟发送心跳。

首页右上角显示 WAN 默认路由和平台 API 的检测状态。平台状态会在页面打开时定期更新。
启动代理后，可以切换节点并测试延迟。节点选择会在内核重启后恢复。

设备分流可从当前 IPv4 DHCP 租约选择，也可以手动填入设备的 IPv4 或 IPv6 地址。
建议为设备设置静态 DHCP 租约。IPv6 地址需要另外设置，地址变化后也要更新策略。
应用设备策略可能会短暂重启代理。选择「智能分流」可清除该地址的自定义覆盖。

Router 安装包版本可在 LuCI 页标题旁查看。FCboard 接口及订阅请求发送
`FastCat/v<客户端兼容版本>/openwrt`，其中兼容版本取自构建时的 `pubspec.yaml`。
配置 Router 的节点下发规则时，可按完整 UA 匹配并将平台筛选设为不限。当前
FCboard 的 UA 分类器可以识别 FastCat 和兼容版本，平台下拉框尚未单列 OpenWrt。
