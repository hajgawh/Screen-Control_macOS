# 参与开发 · Contributing

欢迎提交兼容性报告、界面翻译和小范围修复。请按 [安全反馈](SECURITY.md) 处理漏洞。提交贡献前，请确认你有权按本仓库的 [MIT 许可](LICENSE) 提供改动，保留适用的第三方声明，并说明新引入素材的来源。

We welcome hardware reports, translations and focused patches. Follow [SECURITY.md](SECURITY.md) for vulnerabilities. Contribute only changes you can provide under this project's MIT license. Preserve applicable notices and document new sources.

## 本地验证 · Local checks

在已登录桌面的 Apple Silicon Mac 上运行。Use a graphical session on Apple Silicon with recent Xcode Command Line Tools.

| 命令 / Command | 用途 / Purpose |
| --- | --- |
| `make test` | 构建、签名、输入检查、模拟保护与本机只读枚举 / build, signature, guard and read-only display checks |
| `make preview` | 重新生成双语预览和图标，检查变动后再提交 / regenerate both previews and icon, then review the diff |
| `build/preview check-panel` | 短暂打开面板，检查展开尺寸 / briefly open and measure the panel |
| `make release` | 生成本地发布包 / build local release assets |

修改界面时请同时检查两种语言与明暗外观。不要把真实断屏加入自动化测试。实机测试要保留备用实体屏幕，先推出 Hub 上的存储，并单独记录试关、恢复、缩放与 USB 结果。未测项请明确标注。发布流程见[清单](docs/RELEASE.md)。

Check both languages and appearances for UI changes. Keep real display disconnections out of automated tests. For manual testing, keep another physical display active and eject attached storage first. Report timed recovery, scaling and USB results separately, including untested cases. See the [release checklist](docs/RELEASE.md).
