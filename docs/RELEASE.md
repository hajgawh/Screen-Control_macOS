# 发布清单 · Release checklist

## 准备 / Prepare

- 确认 VERSION、build.sh 的 CFBundleVersion、双语安装示例及 CHANGELOG.md 一致。检查 Bundle ID、LICENSE 和 NOTICE.md。Review versions, identifier, attribution and release notes.
- 检查 Git 待提交清单和作者邮箱。排除个人信息、凭据、设备日志、应用包与构建目录。Review author metadata and the source diff. Exclude personal data, secrets, logs and build outputs.
- 在图形登录会话中按需运行 `make preview` 和 `build/preview check-panel`。检查两种语言和明暗外观。Review both languages and appearances when updating previews.

## 打包 / Package

在 Apple Silicon Mac 上从准备发布的干净源码构建。Build from the exact source revision intended for release.

```sh
make release
version=$(cat VERSION)
cd build
zip="ScreenControl-$version-arm64.zip"
shasum -a 256 -c "$zip.sha256"
unzip -Z1 "$zip"
```

脚本在独立目录构建、运行只读测试、解压并验证签名和随包声明。仅将 ZIP 和 SHA-256 文件写入 build，不上传或创建标签。The isolated build runs read-only checks and verifies the extracted signature and notices. No tag or upload is created.

## 人工验收 / Manual checks

保留备用实体屏幕，先安全推出显示器上的存储。分别记录内外屏试关、提前恢复、定时恢复、持续断开、缩放和 USB 结果。注明芯片、系统、连接方式和未测项。Keep a second physical display available and eject monitor storage. Record hardware, OS, connection path, timed and manual recovery, scaling, USB results and gaps.

## GitHub

1. 确认仓库可见性、Issues 和私密安全报告渠道。Review visibility, Issues and private vulnerability reporting.
2. 为已验证的提交创建对应 v 版本标签，预览版标记为 Pre-release。Tag the verified commit and mark preview builds as pre-releases.
3. 附上同一构建的 ZIP 和校验文件。注明 arm64、私有 API、临时签名、未经公证、已测范围及风险。Attach the matching archive and checksum. Document architecture, private APIs, ad-hoc signing, lack of notarization, tested scope and limitations.
4. 下载发布资产后再次校验。Verify downloaded assets against the published checksum.
