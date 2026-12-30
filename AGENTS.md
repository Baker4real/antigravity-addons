# Antigravity Addons Agent 入口

本仓库维护 Google Antigravity Windows 桌面端的启动器、第三方扩展对账器、只读诊断脚本与 WSL IFEO 存根守卫。

## 关键约束

- 涉及桌面启动、快捷方式或扩展对账逻辑改动后，必须先运行 `pwsh -NoProfile -File .\scripts\Run-Tests.ps1` 全部通过，再经 `antigravity-addons\Deploy-AntigravityAddons.ps1 -Mode Check` 核验漂移。
- 实机受管运行态位于 `D:\agents\hosts\antigravity\addons\` 与 `D:\Apps\Google.Antigravity.Local\`；不得绕过受管部署入口手改运行态文件。
- 辅助脚本 `Open-DesktopShortcut.ps1`、`lib/AntigravityProcessIdentity.ps1` 与 `lib/ProcessProxyReader.ps1` 同步至 `D:\Codex\.codex\scripts\`，检查与发布使用 `scripts/Deploy-CodexHelperScripts.ps1`。
- 本仓库在 GitHub 上公开，提交前不得包含内网 IP、Tailscale 地址、个人邮箱、令牌或凭据；新克隆先运行 `git config core.hooksPath .githooks` 启用隐私与 UTF-8 无 BOM 提交前守卫。
