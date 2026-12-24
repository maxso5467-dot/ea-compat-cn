# EA 工程兼容助手

在自己的电脑上能打开 UML 工程，换到机房却提示“无法识别的数据库格式”？先确认收到的是什么文件，再决定是否需要换扩展名或调整 EA 设置。

**[下载离线版](https://github.com/maxso5467-dot/ea-compat-cn/releases/latest/download/index.html)** · [中文讲解提纲](DEMO.md) · [报告问题](https://github.com/maxso5467-dot/ea-compat-cn/issues)

## 一分钟上手

1. 下载 `index.html`，用 Chrome 或 Edge 打开。电脑无需安装 Node.js。
2. 解压收到的压缩包。选择本地工程，或拖进页面。
3. 根据检测结果处理。页面只读前 64 字节，既不上传文件，也不改写原件。

| 页面提示 | 建议操作 |
| --- | --- |
| Jet 4.0，扩展名为 .eapx | 下载 .eap 副本。在 EA 12 的“工具 → 选项 → 常规”中勾选“使用 Jet 4.0”，完全退出并重开 EA，按 Ctrl+O 选择副本。 |
| Jet 4.0，扩展名为 .eap | 保留备份，按上面的步骤启用 Jet 4.0 后重试。 |
| Jet 3.x | 用原版本打开副本，确认中文和布局。 |
| SQLite | 用支持该格式的 EA 打开源工程，导出带图形信息的 XMI，再到目标版本中导入。 |
| 压缩包、空文件或无法识别 | 核对传输大小，检查是否解压完整，向发送者确认源文件。 |

**副本与原件的字节一致。** 工具不会转换数据库版本。文件头只能提供格式线索，无法证明它一定是 EA 工程，也无法检测模型损坏、密码或授权。不要将陌生数据库作为可信工程打开。

## 实际案例

一份在 EA 17.2 中打开过的 Jet 4.0 工程，在 EA 12.0 Build 1209 上仅改成 .eap 仍然报错。启用 Jet 4.0 并重启后，EA 12 读到了全部 9 张图和 83 条关系。其他版本、数据库结构和系统语言环境的行为可能不同。

如果目标机不能调整选项，让发送者用能打开源工程的 EA 导出 XMI，并包含图形信息。接收者新建空工程或空包，选择“导入 XMI”。检查包结构、中文、图形和跨包关系。跨版本导入可能改变布局，务必保留原件。

## 可选功能：批量导出 PNG

Windows 用户需要自行安装并获授权使用 32 位 EA。本脚本已用 EA 12.0 Build 1209 测试。先保存并关闭源工程，使用短的本地英文路径。先阅读脚本，遵守本机脚本执行策略。

在 Windows PowerShell 中切换到脚本目录，再运行以下命令。请按实际路径替换示例。

```powershell
& "$env:WINDIR\SysWOW64\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -File .\Export-EaDiagrams.ps1 -Project "D:\UML\demo.eap" -Output "D:\UMLout"
```

脚本要求全新的输出目录，路径最多 68 个字符。这是针对旧版导图卡住问题设置的保守限制。脚本先复制工程，再通过 EA 自动化接口按图号输出 PNG。目录内的 `model.eap` 是完整工程副本，分享图片前请检查内容。脚本不调整注册表，也不处理试用版水印。

## 参与开发

运行 `node tests/check.cjs` 检查文件头识别逻辑。测试使用合成字节，不需要真实工程。提交问题时请写明 EA 版本、扩展名、检测结果和已脱敏的报错。请勿上传含个人信息的工程或密钥。

本工具和文档使用 MIT 许可证。Enterprise Architect 属于 Sparx Systems，本项目与厂商无隶属关系，不分发安装包和授权信息。

## 参考资料

- [Sparx Systems 官方仓库格式说明](https://sparxsystems.com/resources/repositories/)
- [EA 部署说明，第 19 页，Jet 4.0 选项](https://sparxsystems.com/downloads/whitepapers/EA_Deployment.bak.pdf#page=19)
- [Enterprise Architect 官网试用入口](https://sparxsystems.com/products/ea/trial/request.html)
