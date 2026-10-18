#!/usr/bin/env bash
#
# Author:   chenyz@chnsys.com.cn
# Since:    2026-10-16
# Desc:     按当前 KDE 配色方案同步切换 Kvantum 主题
#
# 背景：Kvantum 用自己主题里的颜色设置应用调色板，只有颜色缺失时才回落到
# 当前调色板（见 Kvantum Theme-Config 文档）。而 Kvantum 的当前主题存在
# ~/.config/Kvantum/kvantum.kvconfig，不属于 KDE 全局主题的管辖范围——
# 系统明暗切换时 kdeglobals 的 widgetStyle 会跟着变，Kvantum 的 theme= 却不变，
# 于是 Qt 应用（Kate、Dolphin 等）界面配色与系统明暗不一致。
#
# 本脚本读取当前配色方案里窗口底色的感知亮度判断明暗，据此切换 Kvantum 主题。
# 由 kvantum-follow.path 监听 kdeglobals 变化后触发。
#
# 注意配色方案名存放在两层，读取顺序必须与 KConfig 一致：
#   ~/.config/kdeglobals           用户显式改过配色时写在这里
#   ~/.config/kdedefaults/kdeglobals  全局主题写入的默认层（KConfig 把它作为
#                                   kdeglobals 的最低优先级来源）
# 若只读第一层，跟随全局主题自动切换的场景会读到空值而误判。
#
# 用法：
#   kvantum-follow.sh           按当前配色方案同步
#   kvantum-follow.sh --check   只报告判断结果，不做改动

set -euo pipefail

# 浅色 / 深色分别对应的 Kvantum 主题名，换主题时改这两行
readonly THEME_LIGHT='Utterly-Nord-Light'
readonly THEME_DARK='Utterly-Nord'

# KDE 全局配置，用户显式改过配色时 ColorScheme 写在这里
readonly KDEGLOBALS="${HOME}/.config/kdeglobals"
# 全局主题写入的默认层，kdeglobals 里没有 ColorScheme 时实际生效值在这里
readonly KDEDEFAULTS="${HOME}/.config/kdedefaults/kdeglobals"
# Kvantum 当前主题的记录处
readonly KVANTUM_CONF="${HOME}/.config/Kvantum/kvantum.kvconfig"
# Kvantum 主题搜索目录，用来校验目标主题确实存在
readonly KVANTUM_DIRS=("${HOME}/.config/Kvantum" "/usr/share/Kvantum")
# 配色方案搜索目录，按顺序查找
readonly SCHEME_DIRS=("${HOME}/.local/share/color-schemes" "/usr/share/color-schemes")
# 感知亮度阈值（0-255），低于此值判为深色
readonly DARK_THRESHOLD=128

#######################################
# 打印用法
# Stdout: 用法说明
#######################################
usage() {
  cat <<'EOF'
用法: kvantum-follow.sh [--check]

  --check   只报告当前判断结果与 Kvantum 主题，不做任何改动

无参数时：读取 KDE 当前配色方案，按窗口底色亮度判断明暗，
并据此切换 Kvantum 主题（仅在需要变更时执行）。
EOF
}

#######################################
# 读取 INI 风格配置文件里某段的某个键
# Arguments:
#   $1 - 文件路径
#   $2 - 段名，如 [Colors:Window]
#   $3 - 键名
# Stdout: 键值；未找到则无输出
#######################################
read_ini_value() {
  [[ -f "$1" ]] || return 0

  awk -v want_section="$2" -v want_key="$3" '
    /^\[/ {
      section = $0
      gsub(/[[:space:]]/, "", section)
      next
    }
    section == want_section {
      line = $0
      sub(/^[[:space:]]+/, "", line)
      eq = index(line, "=")
      if (eq > 0 && substr(line, 1, eq - 1) == want_key) {
        print substr(line, eq + 1)
        exit
      }
    }
  ' "$1"
}

#######################################
# 读取当前生效的配色方案名
# Stdout: 配色方案名；两层都没有则无输出
#######################################
current_scheme_name() {
  local name

  name="$(read_ini_value "$KDEGLOBALS" '[General]' 'ColorScheme')"
  if [[ -n "$name" ]]; then
    printf '%s\n' "$name"
    return 0
  fi

  read_ini_value "$KDEDEFAULTS" '[General]' 'ColorScheme'
}

#######################################
# 查找配色方案文件
# Arguments:
#   $1 - 配色方案名
# Stdout: 文件路径；未找到则无输出
#######################################
find_scheme_file() {
  local dir
  for dir in "${SCHEME_DIRS[@]}"; do
    if [[ -f "${dir}/$1.colors" ]]; then
      printf '%s\n' "${dir}/$1.colors"
      return 0
    fi
  done
}

#######################################
# 判断配色方案的明暗
# Arguments:
#   $1 - 配色方案文件路径
# Stdout: light 或 dark
# Returns: 0 判定成功；1 取不到窗口底色
#######################################
scheme_is_dark() {
  local rgb r g b brightness

  rgb="$(read_ini_value "$1" '[Colors:Window]' 'BackgroundNormal')"
  [[ -n "$rgb" ]] || return 1

  IFS=',' read -r r g b <<<"$rgb"
  # 感知亮度（Rec.601），比简单平均更贴近人眼观感
  brightness=$(( (299 * r + 587 * g + 114 * b) / 1000 ))

  if (( brightness < DARK_THRESHOLD )); then
    printf 'dark\n'
  else
    printf 'light\n'
  fi
}

#######################################
# 检查 Kvantum 主题是否已安装
# Arguments:
#   $1 - 主题名
# Returns: 0 存在；1 不存在
#######################################
kvantum_theme_exists() {
  local dir
  for dir in "${KVANTUM_DIRS[@]}"; do
    [[ -d "${dir}/$1" ]] && return 0
  done
  return 1
}

# ---- 参数解析 ----
readonly CHECK_ONLY="${1:-}"
if [[ -n "$CHECK_ONLY" && "$CHECK_ONLY" != "--check" ]]; then
  if [[ "$CHECK_ONLY" == "-h" || "$CHECK_ONLY" == "--help" ]]; then
    usage
    exit 0  # 正常退出
  fi
  usage >&2
  exit 1  # 参数非法
fi

# ---- 判定当前明暗 ----
scheme_name="$(current_scheme_name)"
if [[ -z "$scheme_name" ]]; then
  printf '错误：读不到 [General] ColorScheme，已查过：\n' >&2
  printf '      %s\n      %s\n' "$KDEGLOBALS" "$KDEDEFAULTS" >&2
  exit 2  # 配置缺失
fi

scheme_file="$(find_scheme_file "$scheme_name")"
if [[ -z "$scheme_file" ]]; then
  printf '错误：找不到配色方案文件 %s.colors\n' "$scheme_name" >&2
  printf '      搜索目录：%s\n' "${SCHEME_DIRS[*]}" >&2
  exit 2
fi

if ! mode="$(scheme_is_dark "$scheme_file")"; then
  printf '错误：%s 里没有 [Colors:Window] BackgroundNormal\n' "$scheme_file" >&2
  exit 2
fi

if [[ "$mode" == dark ]]; then
  target="$THEME_DARK"
else
  target="$THEME_LIGHT"
fi

current="$(read_ini_value "$KVANTUM_CONF" '[General]' 'theme')"

printf '配色方案 %s -> %s；Kvantum 当前 %s，应切换到 %s\n' \
  "$scheme_name" "$mode" "${current:-未设置}" "$target"

if [[ "$CHECK_ONLY" == "--check" ]]; then
  [[ "$current" == "$target" ]] && printf '状态：一致，无需改动\n' || printf '状态：不一致，需要切换\n'
  exit 0
fi

# ---- 切换 ----
if [[ "$current" == "$target" ]]; then
  printf '状态：已一致，无需改动\n'
  exit 0
fi

if ! kvantum_theme_exists "$target"; then
  printf '错误：Kvantum 主题 %s 未安装\n' "$target" >&2
  exit 3  # 依赖缺失
fi

# kvantummanager --set 需要会话环境（DISPLAY / WAYLAND_DISPLAY /
# DBUS_SESSION_BUS_ADDRESS）；systemd 用户服务会从用户管理器继承这些变量。
# 缺显示环境时它会静默返回成功但不写配置，故此处先做前置校验并复核结果。
if ! kvantummanager --set "$target"; then
  printf '错误：kvantummanager 切换失败\n' >&2
  exit 4  # 切换失败
fi

applied="$(read_ini_value "$KVANTUM_CONF" '[General]' 'theme')"
if [[ "$applied" != "$target" ]]; then
  printf '错误：切换后主题仍为 %s，未生效（检查显示环境）\n' "${applied:-未设置}" >&2
  exit 4
fi

printf '已切换 Kvantum 主题：%s -> %s\n' "${current:-未设置}" "$applied"
