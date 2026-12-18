# Anarlog-ZH

[Anarlog](https://github.com/fastrepl/anarlog) 的非官方简体中文构建，适用于 Apple Silicon 和 macOS 15 及以上版本。保留应用名 Anarlog。上游社区代码采用 MIT 许可证。此仓库不发布企业版。

## 安装与更新

在 [Releases](https://github.com/MeguruNo1/Anarlog-ZH/releases) 下载 DMG 或 ZIP。请先备份笔记，停止录音并退出旧版本。下载后可用同一发布页的 SHA256SUMS 校验。此构建仅使用临时签名，未经 Apple 公证。macOS 可能阻止首次启动，或要求重新授予权限。请确认来源和校验值，保留系统安全设置。

本构建沿用 com.anarlog.gpui.sandbox 和 ~/.anarlog-gpui-sandbox/。官方稳定版使用另一套存储。安装包不会自动导入官方版数据，也不含个人模型、密钥或转录服务。首次安装后在设置中选择简体中文。已配置的自定义本地转录服务继续由本机管理。

应用通过 Sparkle 检查本仓库的更新，使用 Ed25519 验证新包。菜单可手动检查，自动检查间隔为 24 小时。请在录音结束后确认更新。发现可用更新时尝试备份 SQLite 数据库到数据目录下的 backups，音频文件请另行备份。恢复时先退出应用，另存现有数据目录，再使用对应旧版安装包和与其兼容的完整备份。请勿直接覆盖打开的数据库。

## 维护

- [Build](https://github.com/MeguruNo1/Anarlog-ZH/actions/workflows/build.yml) 每天北京时间 09:17、21:17 检查上游稳定版。GitHub 可能延迟执行。手动触发时留空可检查更新，指定 2.0.19 等版本号，同版本再发布会递增修订号。
- 词库 zh.json 优先，继承上一版发布的译文。新增英文通过 GPT-6.2 Sol 翻译、复核，校验占位符和标签。模型调用有单次任务 1 美元估算预算，实际费用以 OpenAI 账单为准。无新增文案时跳过调用。
- 仅翻译任务与手动 GPT 测试读取 OPENAI_API_KEY。公开界面文案可发送到 OpenAI。应用本身不含此密钥。请勿提交个人数据。
- ui.patch 接入上游尚未本地化的控件。补丁冲突或缺失语言条目会阻止发布。新增硬编码文案仍需人工检查。
- macOS 运行器构建 ARM64 Release，打包并验证签名、更新模块、语言表、临时配置启动和 SQLite。签名任务只读取 SPARKLE_PRIVATE_KEY，公钥固定在 sparkle.pub。发布任务单独获得写权限。
- [Release](https://github.com/MeguruNo1/Anarlog-ZH/actions/workflows/release.yml) 也可输入已成功的 Native 运行编号重新打包。构建或发布失败时查看 Issues。仓库长期不活动时请确认定时任务仍启用。
- 本项目不包含 Apple Developer ID 或公证证书。云账户、系统录音权限和实际会议转录须在本机验证。
