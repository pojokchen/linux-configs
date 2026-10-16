#!/usr/bin/env bash
#
# Author:   chenyz@chnsys.com.cn
# Since:    2026-10-16
# Desc:     批量设置 Kate 主题背景类颜色的 alpha 并同步别名
#
# Kate 对文档里存在的行会把背景填两次、对最后一行以下只填一次（详见 THEMES.md），
# 半透明色叠加后的不透明度为 1-(1-a)²，与单次填充存在落差，因此调 alpha 需要反复试值。
# 手工改要动 4 个文件里的 12 处，本脚本只改 2 份来源文件并自动同步别名。
#
# 用法: set-alpha.sh <两位十六进制>

set -euo pipefail

# 脚本所在目录，同时是主题文件所在目录
readonly DIR="$(cd "$(dirname "$0")" && pwd)"
# 需要统一 alpha 的背景类角色，其余角色不动
readonly ROLES='BackgroundColor IconBorder TemplateBackground'
# 唯一来源文件；Atom One 别名由 sync-alias.sh 生成，本脚本不直接改
readonly SOURCES=('Breeze Dark.theme' 'Breeze Light.theme')

#######################################
# 打印用法
# Stdout: 用法说明
#######################################
usage() {
  cat <<'EOF'
用法: set-alpha.sh <两位十六进制>

  两位十六进制 alpha，大小写均可，例如 00 / 45 / b0 / ff。
  只作用于背景类角色: BackgroundColor / IconBorder / TemplateBackground

示例:
  ./set-alpha.sh 45    # 约 27% 不透明，编辑区明显透出壁纸
  ./set-alpha.sh b0    # 约 69% 不透明，文字对比好但接近白板
  ./set-alpha.sh 00    # 全透明，文字对比全靠壁纸
  ./set-alpha.sh ff    # 不透明，两次填充落差归零

改完需重启 Kate 才会生效。
EOF
}

#######################################
# 校验并规范化 alpha 参数
# Arguments:
#   $1 - 待校验的 alpha 字符串
# Stdout: 规范化后的大写两位十六进制
# Returns: 0 合法；1 非法
#######################################
normalize_alpha() {
  local raw="${1:-}"

  # 必须是恰好两位十六进制，不接受 0x 前缀或三位以上
  if [[ ! "$raw" =~ ^[0-9A-Fa-f]{2}$ ]]; then
    return 1
  fi

  printf '%s\n' "${raw^^}"
}

# ---- 参数解析 ----
if [[ $# -ne 1 ]]; then
  usage >&2
  exit 1  # 参数个数不对
fi

if ! ALPHA="$(normalize_alpha "$1")"; then
  printf '错误: alpha 必须是两位十六进制，收到 "%s"\n\n' "$1" >&2
  usage >&2
  exit 1  # 参数校验失败
fi

# ---- 修改来源文件 ----
printf '设置 alpha 为 #%s\n' "$ALPHA"
python3 -I - "$DIR" "$ALPHA" "$ROLES" "${SOURCES[@]}" <<'PY'
import json
import os
import sys

base, alpha = sys.argv[1], sys.argv[2]
roles = sys.argv[3].split()
sources = sys.argv[4:]

for src in sources:
    path = os.path.join(base, src)
    if not os.path.isfile(path):
        sys.exit('错误: 找不到主题文件 %s' % path)

    with open(path, encoding='utf-8') as f:
        data = json.load(f)

    editor_colors = data['editor-colors']
    for role in roles:
        old = editor_colors[role]
        # 去掉原有 alpha 前缀只保留 RRGGBB，没有前缀时原样保留
        rgb = old[3:] if len(old) == 9 else old[1:]
        editor_colors[role] = '#' + alpha + rgb

    with open(path, 'w', encoding='utf-8') as f:
        json.dump(data, f, indent=4, ensure_ascii=False)
        f.write('\n')

    print('  %-20s BackgroundColor = %s' % (src, editor_colors['BackgroundColor']))

# 叠加换算：存在的行填两次，最后一行以下填一次
a = int(alpha, 16) / 255
doubled = 1 - (1 - a) ** 2
print()
print('alpha = 0x%s (%d/255 = %.1f%% 不透明)' % (alpha, int(alpha, 16), a * 100))
print('  存在行（填 2 次）      : %.1f%%' % (doubled * 100))
print('  最后一行以下（填 1 次）: %.1f%%' % (a * 100))
print('  两者落差               : %.1f 个百分点' % ((doubled - a) * 100))
PY

# ---- 同步别名 ----
printf '\n同步别名:\n'
"$DIR/sync-alias.sh"

printf '\n完成。重启 Kate 后生效。\n'
