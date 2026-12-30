---
type: readme
title: Antigravity 桌面扩展与启动器运维
tags: [antigravity, addons, launcher, wsl-guard]
intent: 说明 Antigravity 第三方插件对账器、桌面启动器与 WSL 存根守卫的源码入口、部署与验证命令
---

# Antigravity 桌面扩展与启动器运维

本仓库从 `D:\agents\projects\统一环境` 拆分独立（2026-12-30），集中维护 Google Antigravity Windows 桌面端的非侵入扩展、受管启动器、代理/额度只读诊断与 WSL 存根守卫，与 `claude-mods`、`dsh-plugins` 保持对等的单宿主项目边界。

## 目录结构

| 路径 | 职责 |
| --- | --- |
| `antigravity-addons/` | 第三方叠加插件对账器（`desktop-zhcn`、`pulse`、`context-viewer`、`updater`、`wsl`）、退出接力与原子部署脚本 [Deploy-AntigravityAddons.ps1](antigravity-addons/Deploy-AntigravityAddons.ps1) |
| `antigravity/` | 受管启动器源码 [LaunchAntigravity.cs](antigravity/LaunchAntigravity.cs)、桌面/OAuth/代理只读探针 [Test-AntigravityDesktop.ps1](antigravity/Test-AntigravityDesktop.ps1)、额度健康检查 [Get-AntigravityQuotaHealth.cjs](antigravity/Get-AntigravityQuotaHealth.cjs)、插件状态只读核验 [Get-AntigravityCustomizationStatus.ps1](antigravity/Get-AntigravityCustomizationStatus.ps1) 与 WSL 补丁工具 [patch_wsl.py](antigravity/patch_wsl.py) |
| `wsl-guard/` | 已卸载 WSL 主机上的 IFEO 静默存根守卫 [wsl-disabled.cs](wsl-guard/wsl-disabled.cs) |
| `lib/`、`Open-DesktopShortcut.ps1` | Antigravity 进程身份识别、PEB 代理读取与桌面快捷方式受管打开器（同步至 `D:\Codex\.codex\scripts\`） |
| `tests/`、`scripts/` | 契约回归入口 [Test-AntigravityDesktopContracts.ps1](tests/Test-AntigravityDesktopContracts.ps1)、一键测试脚本 [Run-Tests.ps1](scripts/Run-Tests.ps1) 与受管辅助脚本部署器 [Deploy-CodexHelperScripts.ps1](scripts/Deploy-CodexHelperScripts.ps1) |

## 常用命令

```powershell
# 运行全部回归测试（桌面契约、启动器、WSL 补丁、额度健康、插件对账器）
pwsh -NoProfile -File .\scripts\Run-Tests.ps1

# 检查或原子部署扩展对账器与 LaunchAntigravity.exe
pwsh -NoProfile -File .\antigravity-addons\Deploy-AntigravityAddons.ps1 -Mode Check
pwsh -NoProfile -File .\antigravity-addons\Deploy-AntigravityAddons.ps1 -Mode Apply

# 检查或同步 D:\Codex\.codex\scripts 下的桌面快捷方式与代理读取辅助库
pwsh -NoProfile -File .\scripts\Deploy-CodexHelperScripts.ps1 -Mode Check
```

详细操作见 [antigravity/README.md](antigravity/README.md)、[antigravity-addons/README.md](antigravity-addons/README.md) 与 [wsl-guard/README.md](wsl-guard/README.md)。
