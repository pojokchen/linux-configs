# Kitty 与 tmux 工作区 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 保持 Kitty 默认创建普通 Zsh 标签页，并通过 `Ctrl+T` 按需进入本地或远程 tmux 持久化工作区，同时提供清晰美观的 tmux 顶部标签栏。

**Architecture:** Kitty 只负责终端窗口与普通标签页，不再自动启动 tmux。Zsh ZLE 负责拦截空闲命令行上的 `Ctrl+T` 并展示 fzf 菜单，菜单直接调用本地 tmux 或复用现有 `__sshc_pick_host` 选择远程主机后启动远程 tmux。tmux 的显示和交互由独立的 XDG 配置文件管理。

**Tech Stack:** Kitty 0.48.1、Zsh/ZLE、fzf、tmux 3.7b、OpenSSH

## Global Constraints

- `Ctrl+Shift+T` 必须保留 Kitty 原生的新建普通标签页行为。
- Kitty 启动时必须进入普通默认 shell，不得自动进入 tmux。
- `Ctrl+T` 只在 Zsh 命令行中打开菜单，不应干扰 Vim、Claude Code、fzf 等前台程序。
- 远程主机选择必须复用现有 `__sshc_pick_host` 和 `__sshc_list_hosts`。
- 不提交仓库中无关的未跟踪文件 `shells/ccr-up.sh`。

---

### Task 1: 添加 Zsh tmux 工作区菜单

**Files:**
- Modify: `/home/chenyz/Codes/github/linux-configs/zshrc`

**Interfaces:**
- Consumes: `__sshc_pick_host()` 返回 SSH 目标；`tmux list-sessions` 提供本地会话。
- Produces: `tmux-workspace()` 命令和 `__tmux_workspace_widget()` ZLE widget。

- [ ] 增加本地 main、选择本地会话、新建命名会话、远程 main 菜单项。
- [ ] 对会话名做非空及字符校验，远程连接使用 `ssh -t HOST 'tmux new-session -A -s main'`。
- [ ] 使用 `zle -N` 与 `bindkey '^T'` 绑定 Ctrl+T。
- [ ] 运行 `zsh -n ~/.zshrc`，预期退出码为 0。

### Task 2: 恢复 Kitty 默认 shell

**Files:**
- Modify: `/home/chenyz/.config/kitty/kitty.conf`

**Interfaces:**
- Produces: Kitty 启动及 `Ctrl+Shift+T` 新标签页均进入默认 shell。

- [ ] 将 `shell /usr/bin/tmux new-session -A -s main` 改为 `shell .`。
- [ ] 不添加 `Ctrl+Shift+T` 映射，保留 Kitty 默认行为。
- [ ] 运行 `kitty +kitten show_config` 并确认 shell 配置可解析。

### Task 3: 配置 tmux 顶部标签栏

**Files:**
- Create: `/home/chenyz/.config/tmux/tmux.conf`

**Interfaces:**
- Produces: tmux 顶部状态栏、活动窗口标签、会话名、主机名和时间显示。

- [ ] 配置 true color、鼠标、历史行数、1-based 窗口编号和自动重编号。
- [ ] 配置顶部状态栏及低对比度深色主题，突出当前窗口和活动窗格边框。
- [ ] 增加 `prefix+r` 重载配置快捷键。
- [ ] 用隔离 socket 启动 tmux server 加载配置，预期无语法错误，然后关闭测试 server。

### Task 4: 集成验证与提交

**Files:**
- Verify: `/home/chenyz/Codes/github/linux-configs/zshrc`
- Verify: `/home/chenyz/.config/kitty/kitty.conf`
- Verify: `/home/chenyz/.config/tmux/tmux.conf`

**Interfaces:**
- Produces: 已验证的普通 Kitty 标签页、按需 tmux 菜单和 tmux 标签栏。

- [ ] 再次运行 Zsh、Kitty、tmux 配置检查。
- [ ] 检查 Git diff，确保不包含 `shells/ccr-up.sh`。
- [ ] 仅提交仓库内的 `zshrc` 与计划文档，提交消息遵循仓库规范。
