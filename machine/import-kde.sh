#!/usr/bin/env bash
#
# Author:   chenyz@chnsys.com.cn
# Since:    2026-10-19
# Desc:     把 machine/kde/ 的快照恢复到 $HOME
#
# 已存在的目标文件会先备份为 <原名>.bak-<时间戳>，不会直接覆盖。
# 恢复后需重新登录，KDE 才会完整读取这些配置。

set -euo pipefail

# 仓库根目录，脚本位于 machine/ 下
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly REPO_ROOT
# 快照目录，其内容相对 $HOME
readonly SNAPSHOT="${REPO_ROOT}/machine/kde"
# 备份后缀，同一次运行内保持一致
STAMP="$(date '+%Y%m%d-%H%M%S')"
readonly STAMP

if [[ ! -d "${SNAPSHOT}" ]]; then
  echo "快照目录不存在: ${SNAPSHOT}，先运行 machine/export-kde.sh" >&2
  exit 2  # 快照目录不存在
fi

restored=0
while IFS= read -r -d '' src; do
  rel="${src#"${SNAPSHOT}/"}"
  dest="${HOME}/${rel}"

  # 不覆盖指向仓库的符号链接，避免把主题资源快照化
  if [[ -L "${dest}" ]]; then
    echo "跳过（目标是符号链接）: ~/${rel}" >&2
    continue
  fi

  if [[ -e "${dest}" ]]; then
    cp -p "${dest}" "${dest}.bak-${STAMP}"
  fi
  mkdir -p "$(dirname "${dest}")"
  cp -p "${src}" "${dest}"
  echo "恢复: ~/${rel}"
  restored=$((restored + 1))
done < <(find "${SNAPSHOT}" -type f -print0)

echo "共恢复 ${restored} 个文件。请重新登录使 KDE 配置生效。"
