# K80 Pro / POCO F7 Ultra Xiaomi Wallet CN

为 `miro` 国际版 **OS4.0.1.0.XOMMIXM** 与 **OS4.0.3.0.XOMMIXM** 恢复国行小米智能卡与“门卡·钥匙”入口。项目包含 Magisk 系统无损覆盖脚本、仅作用于智能卡进程的机型兼容源码，以及本地构建工具。

实测设备是国行 Redmi K80 Pro 刷国际版 ROM。零售 POCO F7 Ultra 没有另行实测，不适用于小米平板、其他型号或其他 OS4 小版本。OS4.0.3.0.XOMMIXM 已验证的是同一台已完成共享 UID 迁移设备的 OTA 后恢复。需要已解锁 Bootloader、Magisk root、已正常工作的 Vector/LSPosed 兼容框架；本项目不提供解锁或 root。

**已验证国行组件加载、官方 eSE 同步返回 0，以及用户确认门卡页面可用；实际添加实体门卡、刷门禁、交通卡和银行卡尚未验证。**

## 为什么只安装钱包还不够

这次实测遇到并处理了三个独立问题：

1. 国际版智能卡 4177 使用独立 UID，国行智能卡 4230 使用 `android.uid.nfc`。普通 APK 更新返回 `INSTALL_FAILED_UID_CHANGED`，必须通过受版本保护的系统组件覆盖进行实验。
2. 覆盖后系统曾沿用国际版包解析缓存，导致旧清单调用新 APK 中不存在的 Provider。现在开机只清理 `MITSMClientGlobal-*` 的解析缓存，不清应用数据。
3. 国行客户端对 `miro` 使用 `Build.PRODUCT` 作为 `deviceModel`，国际版上报 `miro_global`。TSM 创建会话返回 10004，客户端转换为 1010004。仅将该 getter 的返回值改为 `miro` 后，会话和官方同步均成功。

兼容补丁不修改全局 `Build`、产品名、地区、CPLC、设备标识、账号或厂商 APK 签名。只在 `com.miui.tsmclient` 主进程、精确 ROM 与 APK 哈希匹配时生效。服务端策略可能变化，不能保证其他设备或版本也成功。

## 发布内容

- Git 源码树：独立编写的 Smali、Python、shell、测试和脱敏文档，采用 [MIT](LICENSE)。
- [Release](https://github.com/XZLYxz/k80-pro-poco-f7ultra-xiaomi-wallet/releases)：仅提供两份**未修改、未重签名的小米原版 APK**及其哈希清单，详见 [original-apks.json](original-apks.json)。
- 按维护要求，不发布本地编译的兼容补丁 APK、生成的 Magisk ZIP、签名私钥、设备日志或应用备份。兼容补丁须自行构建、使用自己的本地密钥签名。

原版 APK 不属于 MIT 授权范围，仍遵循各自权利和许可条款；见 [NOTICE](NOTICE)。本项目并非小米官方项目。

## 版本锁定

| 组件 | 实测版本 |
| --- | --- |
| 系统 | OS4.0.1.0.XOMMIXM、OS4.0.3.0.XOMMIXM |
| 原国际版智能卡 | 26.08.28.4.g / 4177 |
| 国行原版智能卡 | 26.10.09.4.f / 4230，来自同机型官方 OS4.0.3.0.XOMCNXM |
| 钱包 | 6.114.0.5756.2747 / 20577694 |
| 系统覆盖模块 | k80_wallet_cn / 1.2 |
| 单进程兼容模块 | local.wallet.modelprobe / 1.3-compat |

智能卡新旧 APK 指纹锁定在脚本中；原版 APK 发布哈希及证书指纹见清单。不要删除检查来跨版本尝试。OTA 后需要重新分析，不应盲目启用。

## 安装前必须理解的范围

这是系统卡服务共享 UID 迁移实验，可能重建应用本地数据、影响 NFC 服务或开机。**不要在有必须保留的 NFC 卡片的设备上直接迁移。** 应用 CE/DE 备份不包含完整 eSE 卡片和密钥，不能保证恢复卡片；停用模块不能撤销已经执行的安全单元同步。

官方同步会与安全单元通信，可能初始化或更新管理数据。脚本不自动添加卡片、不主动调用清空 SE、删除卡片或刷固件功能。请自己阅读客户端协议并决定是否接受；不要把准备备份的命令视作接受协议或开卡授权。

以下流程是给愿意自行审查和承担恢复工作的维护者使用的，不是一键通用移植。首次实验应保留 USB 调试和可用的 root 恢复途径。

## 构建系统覆盖包

从 Release 或自己的官方 ROM 取得精确匹配的原版国行智能卡：

```sh
python3 build.py smart-cards \
  --cn-apk /path/to/XiaomiSmartCards-26.10.09.4.f-4230-original.apk
```

输出 `build/K80-Wallet-CN-OS4-v1.2-local.zip`。工具校验整个 APK 的 SHA-256，将原 APK 原封不动放入 ZIP，并从同一 APK 提取两个 arm64 库。不会重签、修改或重新编译厂商 APK，不连接手机、不下载文件，也不覆盖已有输出。

## 构建单进程兼容补丁

需要 Python 3、Java 21（实测工具版本），[JADX 1.5.7](https://github.com/skylot/jadx/releases/tag/v1.5.7) 的 `lib/jadx-1.5.7-all.jar`（含 Smali 汇编器），以及 Android apksigner JAR。某些发行版将 apksig 拆为另一个 JAR，需按系统路径分隔符加入 classpath。

先用自己本地的 JDK keytool 生成密钥；不要提交密钥或密码文件：

```sh
mkdir -p build
keytool -genkeypair -storetype PKCS12 -keystore build/local-signing.p12 \
  -alias local-module -keyalg RSA -keysize 2048 -validity 3650
# 自行创建仅本机可读的 build/signing-pass.txt，内容为刚设置的密钥库密码。
chmod 600 build/local-signing.p12 build/signing-pass.txt
python3 build.py hook \
  --smali-jar /path/to/jadx/lib/jadx-1.5.7-all.jar \
  --apksigner-classpath /path/to/apksigner.jar \
  --keystore build/local-signing.p12 \
  --password-file build/signing-pass.txt \
  --key-alias local-module
```

输出 `build/wallet-model-compat-1.3-local.apk`。只编译本项目独立源码，不从厂商 APK 重建代码。模块不申请 Android 权限，不含厂商签名密钥。若已有其他人签名的同包名补丁，自己新签名的 APK 不能直接覆盖，需审查卸载旧补丁后再安装；不要卸载小米智能卡来处理此问题。

## 在手机上配置

已完成共享 UID 迁移的设备可使用原有迁移确认标记，在 OTA 后的国际版 APK 状态下更新模块。首次迁移脚本仍限定在已实测首次迁移的 OS4.0.1.0.XOMMIXM。

1. 在手机上自行确认没有必须保留的 NFC 卡片，并完成恢复准备。将 `tools/prepare-device.sh` 传到手机，阅读脚本后以 root 运行并显式传入 `--acknowledge-shared-uid-and-no-cards`。它只备份该应用 CE/DE 与原 APK 到 root 私有目录，并创建迁移确认标记；不会备份或擦除 eSE。遇到已有备份会拒绝覆盖。
2. 在 Magisk 从本地安装生成的系统覆盖 ZIP，正常重启并解锁。通过观察前不要反复重启。安装器会装入开机缓存清理脚本。
3. 普通安装小米钱包原版 APK，再安装自己构建的兼容补丁。阅读客户端协议、登录和授权由使用者自行完成。
4. 在框架中启用 `local.wallet.modelprobe`，**仅勾选 `com.miui.tsmclient`、用户 0**。不勾选 NFC、SystemUI、系统框架或其他用户。框架的模块启用和作用域设置会持久保存。
5. 重启智能卡应用，再打开钱包的“门卡·钥匙”。正常官方同步可能与 eSE 通信，确认接受这项影响后再继续。默认付款在系统“感应式支付”中选择“小米钱包”；不要用开机脚本反复覆盖用户的付款选择。

已在当前设备核对过的 Vector CLI 写法（需 root，其他框架未必有此 CLI）：

```sh
sh /data/adb/lspd/cli scope set local.wallet.modelprobe com.miui.tsmclient/0 --json
sh /data/adb/lspd/cli modules enable local.wallet.modelprobe --json
sh /data/adb/lspd/cli scope ls local.wallet.modelprobe --json
```

安装器要求当时仍看到原国际版系统 APK，不能直接覆盖安装到已启用的本模块上。升级或回退先阅读下一节，尤其不要重复执行共享 UID 迁移。

## 持久化、状态与回退

- Magisk 开机运行版本与新旧 APK 检查，然后临时覆盖 `ro.vendor.se.type=HCE,UICC,eSE`。不修改 vendor/product 原文件和全局机型属性。
- `/data/adb/post-fs-data.d/k80-wallet-parse-cache.sh` 只删除该 APK 的解析缓存，使模块关闭时也能重新解析原版 APK。它不删除应用数据；卸载时会清理这个脚本。
- Vector 自身保存模块与唯一作用域。没有额外开机脚本强制重新启用它，因此会尊重使用者后续停用选择。
- 观察前异常重启、版本或哈希不符会停用覆盖模块。保护并非所有启动故障的保证。

```sh
adb shell "su -c 'cat /data/adb/modules/k80_wallet_cn/status'"
```

状态表示系统组件扫描和补丁包存在，不证明框架已经注入、后台同步或实际刷卡成功。注入后日志只记录兼容动作和会话结果码，不记录 CPLC、VAID、会话 ID、APDU 数据或密钥。

回退：在 Magisk 模块页点本模块“操作”以停用并清目标解析缓存，再正常重启；或停用/卸载后重启（外部缓存守卫会处理清单缓存）。兼容补丁可在框架中停用。这样恢复原 APK 和开机属性，**不会恢复已经改变的 SE 数据**；反向 UID 迁移及旧应用数据恢复也没有得到完整验证。不要手动编辑 `packages.xml`、清空 SE 或将恢复出厂当成普通修复步骤。

## 验证

[实测与限制](docs/validation.md) 记录了原错误、单变量试验、官方同步和持久化验证。源码离线检查：

```sh
python3 -m unittest discover -s tests -v
```

相关项目：[6 GHz](https://github.com/XZLYxz/k80-pro-poco-f7ultra-6ghz-unlock)、[触控 240/480](https://github.com/XZLYxz/k80-pro-poco-f7ultra-touch-unlock)。
