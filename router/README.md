# FastCat Router

FastCatAPP 中的独立 Go 模块，与客户端复用同一份定制 Mihomo 源码（`../core`）。目前提供 FastCat 定制 Mihomo 的独立构建入口，以及加密订阅的解密和候选配置校验。支持用 `login` 命令登录 FCboard 并自动拉取加密订阅。参数见 [OpenWrt 使用说明](OPENWRT.md)。

## 在开发机验证

```sh
cd router
mkdir -p out
./scripts/build-core.sh out
FASTCAT_ROUTER_TEST_CORE="$PWD/out/fastcat-router-core" go test -v ./...
go build -o out/fastcat-router .
```

使用已有的加密订阅响应时，将密钥按 Key ID 保存在权限为 0600 的 JSON 文件中。应用只提交通过 Mihomo 校验的候选文件。该阶段不会启动代理或改动防火墙、DNS 和路由。

```sh
out/fastcat-router -keys /private/path/keys.json -dir ./state -core "$PWD/out/fastcat-router-core" stage < encrypted.json
```

下一阶段在隔离的 OpenWrt 25.12 主路由环境完成真实设备会话、连接控制和 LAN 接管，再验证内核故障、系统重启与防火墙重载后的恢复，最后接入 LuCI 和 APK 打包。请勿将生成的配置、密钥、订阅或构建产物提交到仓库。
