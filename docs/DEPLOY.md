# 在另一台 Windows 电脑部署

从 0.5.3 完整部署发布起，源码包含驱动、AR6004 固件和 PCANBasic x64 DLL，不需要从原电脑复制文件。仅适用于 Windows 10/11 x64 和 README 列出的设备。

## 推荐：无需 Python 的离线运行包

1. 在 [Releases](https://github.com/6liunian/t40-radar-windows/releases/tag/v0.5.3-deploy) 下载 `T40Radar-0.5.3-win64-offline.zip`。不要选择 GitHub 自动生成的 Source code ZIP 来代替运行包。
2. 解压整个 ZIP 到本机目录，保留 `T40Radar.exe` 与 `_internal` 的相对位置。
3. 连接 PCAN 和 USBWLAN。右键 `Install-Drivers.cmd`，选择“以管理员身份运行”，完成驱动、TAP 网卡、IP、路由和防火墙配置。提示需要重启时重启 Windows。
4. 双击 `T40Radar.exe`。若设备配置失败，可点击“修复设备配置”。电机需要手动启动。

离线包内包含 Python 运行环境、驱动、公开驱动目录证书、固件和 DLL。WinUSB.sys 由 Windows 自带。驱动安装会将包内公开证书加入本机 Root 和 TrustedPublisher 信任存储，并绑定指定 USBWLAN 设备；不包含私钥。日志位于 `C:\ProgramData\T40Radar\device-setup.log`。

下载后的校验值见同一 Release 中的 `SHA256SUMS.txt`，可用 `Get-FileHash -Algorithm SHA256 <文件路径>` 对照。

## 源码运行

先安装 Python 3.12 x64（包含 Tk 和 py 启动器）。下载源码 ZIP 并完整解压，或克隆仓库。以管理员身份打开 PowerShell，在仓库根目录执行：

```powershell
powershell -ExecutionPolicy Bypass -File .\Setup-Source.ps1 -InstallDevices
.\.venv\Scripts\python.exe desktop\app.py
```

Python 依赖首次安装需要网络；需要完全离线运行请使用上面的运行包。仅检查文件、不安装驱动：`py -3.12 tools\check_deployment.py`。源码启动与打包版本的防火墙规则绑定不同程序路径，切换方式后重新执行对应驱动配置。

资源清单及每个文件的 SHA-256 位于 `tools/deployment-resources.json`。只有 WinUSB 驱动的公开证书随包提供，没有签名私钥。第三方文件归原作者所有，来源和许可说明见 THIRD_PARTY_NOTICES.md。

## 验证边界

发布前检查资源完整性、离线源码测试及打包程序自检；尚未在你的另一台电脑上完成实机验收。0.5.3 修复 CAN/UDP 状态显示与延迟恢复后的过期错误，不代表此前 USB/无线断流根因已全部解决。
