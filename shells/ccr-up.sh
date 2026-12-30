#!/usr/bin/env bash
# --- headroom proxy（后台）+ ccr start（后台）组合启动脚本 ---
# 启动后可用 claude 命令直接连接（HUD 正常显示）
# 供 systemd 服务调用，输出由 journald 接管

# systemd 用户环境 PATH 较精简，补上 headroom 所在目录
export PATH="$HOME/.local/bin:$PATH"
source "$HOME/.zprofile"

PORT_HEADROOM=4086
HEADROOM_BIN="$(command -v headroom)"

port_info=$(command ss -tlnp 2>/dev/null | command grep ":${PORT_HEADROOM} ")

if [[ -n "$port_info" ]]; then
  if ! echo "$port_info" | command grep -qi "headroom"; then
    echo "错误: 端口 ${PORT_HEADROOM} 已被其他进程占用，请先释放该端口" >&2
    exit 1
  fi
  echo "headroom proxy 已在运行"
else
  if [[ -z "$HEADROOM_BIN" ]]; then
    echo "错误: 未找到 headroom 命令" >&2
    exit 1
  fi

  # 后台启动 headroom（nohup 隔离 systemd cgroup）
  nohup "$HEADROOM_BIN" proxy -p "${PORT_HEADROOM}" >/dev/null 2>&1 &
  HR_PID=$!
  sleep 1
  if ! kill -0 "$HR_PID" 2>/dev/null; then
    echo "错误: headroom proxy 启动失败" >&2
    exit 1
  fi
  echo "headroom proxy 已启动 (端口 ${PORT_HEADROOM})"
fi

# 后台启动 ccr 服务
/home/chenyz/.local/share/pnpm/bin/ccr start
if [[ $? -eq 0 ]]; then
  echo "ccr启动成功!"

  # ccr 启动后会把 settings.json 中的 TZ 改为 UTC，这里恢复为上海时区
  SETTINGS_FILE="$HOME/.claude/settings.json"
  if [[ -f "$SETTINGS_FILE" ]]; then
    sed -i -E 's/("TZ"[[:space:]]*:[[:space:]]*)"[^"]*"/\1"Asia\/Shanghai"/' "$SETTINGS_FILE"
    echo "已将 ${SETTINGS_FILE} 中的 TZ 设置为 Asia/Shanghai"
  else
    echo "警告: 未找到 ${SETTINGS_FILE}，跳过时区修正" >&2
  fi
else
  echo "ccr启动失败"
  exit 1
fi
