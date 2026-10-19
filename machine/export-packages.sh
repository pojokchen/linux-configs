#!/usr/bin/env bash
#
# Author:   chenyz@chnsys.com.cn
# Since:    2026-10-19
# Desc:     导出当前机器显式安装的包清单到 packages/
#
# 只记录「亲手安装」的包：官方仓库用 pacman -Qqen，AUR/外来包用 pacman -Qqem，
# Flatpak 应用单独一份。依赖包不记录，恢复时由包管理器自行解析。

set -euo pipefail

# 仓库根目录，脚本位于 machine/ 下
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly REPO_ROOT
# 包清单输出目录
readonly OUT_DIR="${REPO_ROOT}/packages"

#######################################
# 把命令输出写成带生成说明的清单文件
# Globals:
#   OUT_DIR
# Arguments:
#   $1 - 输出文件名（位于 OUT_DIR 下）
#   $2 - 清单内容说明
#   $3 - 产生清单的命令（写入文件头，供人工核对）
# Stdin:  清单正文，每行一个条目
# Stdout: 写入的文件路径与条目数
#######################################
write_list() {
  local file="${OUT_DIR}/$1"
  local desc="$2"
  local source_cmd="$3"
  local body count

  body="$(cat)"
  count="$(printf '%s\n' "${body}" | grep -cve '^$' || true)"

  {
    echo "# 由 machine/export-packages.sh 生成，请勿手改"
    echo "# 生成时间: $(date '+%F %T')"
    echo "# ${desc}"
    echo "# 来源命令: ${source_cmd}"
    printf '%s\n' "${body}"
  } > "${file}"

  echo "${file}  ${count} 条"
}

mkdir -p "${OUT_DIR}"

pacman -Qqen | sort | write_list pkglist.txt \
  "官方仓库显式安装包" "pacman -Qqen"
pacman -Qqem | sort | write_list aurlist.txt \
  "AUR / 外来包，恢复时用 paru 安装" "pacman -Qqem"

if command -v flatpak >/dev/null 2>&1; then
  flatpak list --app --columns=application | sort | write_list flatpak.txt \
    "Flatpak 应用 ID" "flatpak list --app --columns=application"
else
  echo "未安装 flatpak，跳过 packages/flatpak.txt" >&2
fi
