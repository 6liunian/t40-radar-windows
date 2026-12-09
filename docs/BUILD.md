# 依赖、构建与验证

部署修订：桌面 0.5.3，加独立网页伴侣；2026-12-09 补齐部署资源。主源码与两份实验补丁分别保存，没有自动合并实验传输配置。

## Python 环境

Windows x64、Python 3.12（含 Tk）；仓库根目录执行：

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe tools\run_tests.py
```

`desktop/requirements-build.txt` 是原本机打包环境的版本清单；安装包构建还需安装该文件中的依赖与 NSIS。离线测试无需 USB/CAN 硬件；硬件运行依赖下述资源，不能直接把源码 ZIP 当安装程序使用。

## 随源码提供的硬件资源

| 资源 | 放置位置 / 配置 |
| --- | --- |
| AR6004 hw3.0 `fw.ram.bin` 和 `bdata.bin` | `native_windows/firmware/`，哈希见该目录 MANIFEST.md |
| PEAK PCAN-Basic x64 DLL | `windows/pcan-basic-x64/x64/PCANBasic.dll` |
| PCAN 驱动 | 包内 desktop/assets/drivers/pcan；由设备配置脚本安装 |
| WinUSB | 包内 desktop/assets/drivers/winusb，绑定 `0cf3:1022` |
| OpenVPN TAP-Windows6 | 包内 desktop/assets/drivers/tap，由配置脚本创建专用网卡 |

下表中的固件、PCAN 驱动与 DLL、TAP 驱动及 WinUSB 配置已提供；加载器会校验固件哈希。厂家 SDK 和驱动下载入口：[PEAK](https://www.peak-system.com/)、[Zadig](https://zadig.akeo.ie/)、[TAP-Windows6](https://github.com/OpenVPN/tap-windows6)。

完整资源由 `tools/check_deployment.py` 检查。新电脑操作步骤见 [DEPLOY.md](DEPLOY.md)。包内证书为公开驱动目录证书，不含私钥。

配置脚本可能需要管理员权限，会安装驱动、创建专用 TAP、配置地址/路由与防火墙规则；先阅读脚本参数，不要将 `Install` 用于普通单元测试。

## 构建桌面安装器

在上述资源齐备后：

```powershell
.\.venv\Scripts\python.exe -m pip install -r desktop\requirements-build.txt
.\desktop\build.ps1 -Nsis 'C:\tools\nsis\makensis.exe'
.\dist\T40Radar\T40Radar.exe --self-test "$env:TEMP\t40-selftest.json"
```

PyInstaller 生成目录版，NSIS 生成安装包及 SHA-256。`--self-test` 检查固件、动态库和绘图，不连接真实 USB/CAN。本次 Release 提供已自检的目录式离线运行包；NSIS 安装 EXE 仍可按此流程自行构建。

## 实验与诊断

`experiments/comparison-2129.patch` 与 `experiments/queue-audit.patch` 均以历史 0.5.2 主源码为起点，0.5.3 请勿直接套用，分别应用，不能连续叠加。使用独立副本：`git apply --check experiments/queue-audit.patch`，再执行 `git apply`。

指标版运行后，`tools/capture_metrics.py` 采集约 180 秒；`tools/read_only_load.py` 仅在新鲜遥测显示停转时读取雷达 `/dev/zero`。工具会产生本机日志，提交前需自行脱敏。

旧 Linux 与 VM 脚本仅作参考，网卡名、允许接入的 MAC、子网与用户目录须按本机修改；它们不是 Windows 桌面入口。
