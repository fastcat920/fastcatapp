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

在终端提示时输入密码。程序会登录、获取订阅地址、下载加密订阅、解密并校验。成功后生成 `state/candidate.yaml`。密码和账号会话只用于本次命令。重新运行可再次拉取。

如果有真实加密订阅响应，再执行下面的命令。将两个 `/path/to/` 路径换成路由器上实际文件的位置。密钥文件是按 Key ID 索引的 JSON，权限设为 `0600`。

```sh
./fastcat-router -core "$PWD/fastcat-router-core" -dir "$PWD/state" -keys /path/to/keys.json stage < /path/to/encrypted.json
```

成功时生成 `state/candidate.yaml`。候选文件含节点凭据，请保留文件的私有权限。此版本的范围是命令行验证，LAN 接管、LuCI 管理和 APK 安装包仍待实现。

## 从源码构建

在 FastCatAPP 目录执行 `router/scripts/build-openwrt.sh amd64` 或 `router/scripts/build-openwrt.sh arm64`。产物位于 `router/out/openwrt/`。
