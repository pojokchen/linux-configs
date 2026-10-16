#!/usr/bin/env bash
#
# Author:   chenyz@chnsys.com.cn
# Since:    2026-10-16
# Desc:     由 Breeze 主题生成同名别名主题，避免同一套配色改两遍
#
# Kate / KSyntaxHighlighting 的主题名取自文件内容里的 metadata.name，
# 而不是文件名（见 syntax-highlighting 的 themedata.cpp），
# 所以「一个名字一个文件」无法用软链接合并。
#
# 因此以 Breeze Dark / Breeze Light 为唯一来源：
#   Breeze Dark.theme   -> Atom One Dark Transparent.theme
#   Breeze Light.theme  -> Atom One Light Transparent.theme
# 别名只改 metadata.name，其余内容原样复制。
#
# 注意：Breeze Dark / Breeze Light 这两个名字是 themeForPalette() 回落时
# 按名查找的目标，不能改名或删除，否则自动明暗切换会失效。
#
# 用法：改完 Breeze *.theme 后执行 ./sync-alias.sh

set -euo pipefail

readonly DIR="$(cd "$(dirname "$0")" && pwd)"

python3 -I - "$DIR" <<'PY'
import json
import os
import sys

base = sys.argv[1]

# (来源文件, 别名文件, 别名的 metadata.name)
PAIRS = [
    ('Breeze Dark.theme',  'Atom One Dark Transparent.theme',  'Atom One Dark Transparent'),
    ('Breeze Light.theme', 'Atom One Light Transparent.theme', 'Atom One Light Transparent'),
]

updated = 0
for src, dst, name in PAIRS:
    src_path = os.path.join(base, src)
    dst_path = os.path.join(base, dst)

    if not os.path.isfile(src_path):
        sys.exit('错误：找不到来源文件 %s' % src_path)

    with open(src_path, encoding='utf-8') as f:
        data = json.load(f)
    data['metadata']['name'] = name
    new = json.dumps(data, indent=4, ensure_ascii=False) + '\n'

    old = None
    if os.path.isfile(dst_path):
        with open(dst_path, encoding='utf-8') as f:
            old = f.read()

    if old == new:
        print('  未变化  %s' % dst)
        continue

    with open(dst_path, 'w', encoding='utf-8') as f:
        f.write(new)
    print('  已生成  %s  (name=%s)' % (dst, name))
    updated += 1

print('完成：%d 个别名文件更新' % updated)
PY
