#!/bin/sh
# fzf 预览脚本：自动识别文件类型并选择最佳预览方式
# 支持：图片、PDF、Markdown、压缩包、HTML、源码、目录等

read -r input || exit

# 提取路径和行号（兼容 rg 的 file:line:content 格式）
case "$input" in
  *:*)
    file="${input%%:*}"
    line="${input#*:}"
    line="${line%%:*}"
    ;;
  *)
    file="$input"
    line=""
    ;;
esac

file=$(echo "$file" | sed "s/^'//;s/'$//")
[ -z "$file" ] && exit

# 目录
[ -d "$file" ] && { lsd --tree "$file" 2>/dev/null || ls -la "$file"; exit; }
[ ! -f "$file" ] && exit

# 先按扩展名匹配（某些格式 MIME 不准确）
case "$file" in
  *.md|*.markdown)
    glow -s dark "$file" 2>/dev/null | head -500
    exit
    ;;
  *.doc|*.docx)
    pandoc -t plain "$file" 2>/dev/null | head -500
    exit
    ;;
esac

# 用 file 命令获取 MIME 类型（扩展名匹配不到的使用 MIME）
mime=$(file --mime-type "$file" 2>/dev/null | cut -d: -f2 | tr -d ' ')

case "$mime" in
  # 图片 → chafa 转 ANSI（任何终端都支持）
  image/*)
    chafa --fill=block --symbols=block "${file}" 2>/dev/null
    ;;

  # Markdown → glow 渲染（更美观）
  text/markdown)
    glow -s dark "$file" 2>/dev/null | head -500
    ;;

  # PDF → pdftotext 提取文字
  application/pdf)
    echo "📄 PDF: $(basename "$file")"
    echo ""
    pdftotext "$file" - 2>/dev/null | head -300
    ;;

  # 压缩包
  application/zip|application/x-rar*|application/gzip|application/x-bzip*|application/x-xz|application/x-7z*)
    case "$file" in
      *.zip|*.ZIP)     unzip -l "$file" 2>/dev/null ;;
      *.rar|*.RAR)     unrar l "$file" 2>/dev/null ;;
      *.7z|*.7Z)       7z l "$file" 2>/dev/null ;;
      *)               echo "📦 压缩文件: $(basename "$file")"; ls -lh "$file" ;;
    esac
    ;;

  # HTML → w3m 文本渲染
  text/html)
    w3m -dump "$file" 2>/dev/null | head -500
    ;;

  # 纯文本 / 源码（含 .sh, .py, .js, .json, .md 等）→ bat
  text/*|application/json|application/xml|application/x-httpd-php)
    if [ -n "$line" ] && [ "$line" -gt 0 ] 2>/dev/null; then
      bat --style=numbers --color=always -r "$line:" "$file" 2>/dev/null | head -500
    else
      bat --style=numbers --color=always "$file" 2>/dev/null | head -500
    fi
    ;;

  # torrent
  application/x-bittorrent)
    transmission-show "$file" 2>/dev/null
    ;;

  # Office 文档 → pandoc 转纯文本
  application/msword|application/vnd.openxmlformats*|application/vnd.ms-*)
    pandoc -t plain "$file" 2>/dev/null | head -500
    ;;

  # 二进制/其他 → 显示基本信息
  *)
    size=$(ls -lh "$file" | awk '{print $5}')
    echo "$(basename "$file")  ($mime, $size)"
    ;;
esac
