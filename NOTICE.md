# 项目声明与来源 · Notices

## 许可与归属

Mac Screen Control 是独立社区项目，与 Apple 或下列工具的开发者没有隶属、合作或背书关系。项目贡献者提供的原创代码、文档与图标采用 [MIT 许可](LICENSE)。分发软件副本或实质性部分时，请一并保留 LICENSE 中的版权和许可声明。软件按现状提供，完整条款以英文 LICENSE 为准。

macOS、MacBook、Swift 等名称用于说明兼容性。第三方商标、系统字体、框架和系统符号的权利归各自权利人。本项目的许可不授予这些权利。界面通过系统 API 显示 [SF Symbols](https://developer.apple.com/design/human-interface-guidelines/sf-symbols/)，应用图标由 [SwiftUI 图形代码](Sources/Mark.swift) 绘制。预览图用于展示应用界面。

## References and attribution

Mac Screen Control is an independent community project. Apple and the projects below do not sponsor or endorse it. Original project code, documentation and artwork are offered under the [MIT License](LICENSE). Keep the copyright and permission notices with copies or substantial portions of the software. The software is provided as is. Third-party trademarks, fonts, frameworks and system symbols remain subject to their respective owners’ terms. The UI uses system symbols at runtime. The app icon is drawn with SwiftUI primitives.

以下资料用于了解接口、功能和兼容性。构建不下载这些项目，应用运行也不需要安装它们。These references informed the design and compatibility research. They are not build or runtime dependencies.

- [disable-monitor · DisplayData.h](https://github.com/janten/disable-monitor/blob/master/DisplayData.h) — SkyLight 函数签名 / function signatures
- [MacDisplay](https://github.com/jjongkwann/MacDisplay) — 连接机制与恢复限制 / connection and recovery behavior
- [BetterDisplay](https://betterdisplay.pro/guide/interface-reference/app-menu/device-menu/header-and-connection/) · [Lunar](https://lunar.fyi/faq) — 待机与机型差异 / standby and hardware limitations
- [Temperature Bar](https://github.com/hajgawh/Temperature-Bar_macOS) — 菜单栏界面与仓库组织参考 / menu bar and repository design

开发中使用了 OpenAI Codex 辅助编程和文档编写，Antigravity CLI 中的 Gemini 协助编写 USB 观察脚本。OpenAI Codex assisted with code and documentation. Gemini via Antigravity CLI assisted with the USB observation script. These tools are not included in the app.
