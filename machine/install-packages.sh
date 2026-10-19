#!/usr/bin/env bash
#
# Author:   chenyz@chnsys.com.cn
# Since:    2026-10-19
# Desc:     按 packages/ 清单在新机器上补齐软件包
#
# 全部使用 --needed，已安装的包不会被重装或降级。
# AUR 清单交给 paru；官方包交给 pacman，需要 root。

set -euo pipefail

# 仓库根目录，脚本位于 machine/ 下
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly REPO_ROOT
# 包清单目录
readonly LIST_DIR="${REPO_ROOT}/packages"

#######################################
# 读取清单，去掉注释与空行
# Arguments:
#   $1 - 清单文件路径
# Stdout: 每行一个包名
# Returns:
#   0 文件存在；2 文件缺失
#######################################
read_list() {
  local file="$1"
  if [[ ! -f "${file}" ]]; then
    echo "清单不存在: ${file}" >&2
    return 2  # 清单文件缺失
  fi
  grep -ve '^#' -e '^$' "${file}"
}

# ---- 官方仓库 ----
echo "安装官方仓库包..."
read_list "${LIST_DIR}/pkglist.txt" | sudo pacman -S --needed -

# ---- AUR ----
aur_pkgs="$(read_list "${LIST_DIR}/aurlist.txt")"
if [[ -n "${aur_pkgs}" ]]; then
  if ! command -v paru >/dev/null 2>&1; then
    echo "未安装 paru，AUR 清单未安装。先安装 paru 再重跑本脚本。" >&2
    exit 3  # 缺少 paru
  fi
  echo "安装 AUR / 外来包..."
  printf '%s\n' "${aur_pkgs}" | paru -S --needed -
fi

# ---- Flatpak ----
if [[ -f "${LIST_DIR}/flatpak.txt" ]] && command -v flatpak >/dev/null 2>&1; then
  flatpak_apps="$(read_list "${LIST_DIR}/flatpak.txt")"
  if [[ -n "${flatpak_apps}" ]]; then
    echo "安装 Flatpak 应用..."
    printf '%s\n' "${flatpak_apps}" | xargs -r flatpak install -y flathub
  fi
fi

echo "软件包安装完成。"
