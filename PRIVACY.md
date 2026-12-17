# 隐私说明 · Privacy

## 应用与命令行

ScreenControl 在本机运行，无账号、分析 SDK、自动更新检查或应用内崩溃上报。应用和随附脚本不主动向网络发送设备信息。macOS 自身的诊断服务和 GitHub 的网站服务不在此说明范围内。

| 用途 | 读取内容 | 保留方式 |
| --- | --- | --- |
| 显示列表与切换 | 屏幕名称、系统 ID、内置状态、镜像与在线状态、分辨率和刷新率 | 当前进程内存，命令行可打印摘要 |
| 核对外屏模式 | 厂商、型号、系统提供的序列号、模式 ID 与像素尺寸 | 临时内存，用于避免给错误的设备应用配置 |
| 试关恢复 | 目标屏幕 ID | 作为参数传给本机辅助进程 |
| 可选 USB 观察 | USB 设备树、名称和注册 ID | 终端输出与临时文件，脚本退出时尝试清理 |

应用不录屏，不读取屏幕画面，不建立持久的设备档案。系统可能自行保存显示配置。重定向的终端输出、手动截图和异常中断后遗留的临时文件由使用者管理。提交反馈前，请删除序列号、用户名、本机路径、设备标识和无关窗口内容。

## App and CLI

ScreenControl runs locally. It has no accounts, analytics SDK, update checks or in-app crash reporting. The app and included scripts do not transmit device data. This notice excludes macOS diagnostics and GitHub services.

Display names, IDs, status and modes are held in memory. The CLI can print a summary. Mode matching temporarily reads vendor, model and serial numbers supplied by macOS, pixel dimensions and mode IDs. The recovery helper receives a display ID as a local process argument. The app does not capture screen contents or maintain persistent hardware profiles. macOS may retain display settings.

The optional USB script prints device names, topology and registry IDs. It uses temporary files and attempts cleanup on exit. You control saved output, screenshots and any files left after interruption. Redact personal paths, usernames, serial numbers, device identifiers and unrelated screen content before sharing reports.
