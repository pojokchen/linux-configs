#!/usr/bin/env bash
#
# Author:   chenyz@chnsys.com.cn
# Since:    2026-10-19
# Desc:     把 KDE 当前选择导出为 machine/kde/ 下的快照
#
# 这些文件会被图形界面随时回写（切换主题、改快捷键、调面板都会改），
# 因此不做成指向仓库的符号链接，只在主动运行本脚本时覆盖进仓库。
# 主题资源本身（配色、Kvantum、壁纸等）由仓库其他目录经符号链接管理，不在此处。
#
# 安全约束：以下文件含密钥，整文件排除，需在新机器上重建：
#   plasma-org.kde.plasma.desktop-appletsrc  面板布局里嵌了 PlasmaLLM 的 API key
#   systemd/user/aria2.service               ExecStart 里带 --rpc-secret

set -euo pipefail

# 仓库根目录，脚本位于 machine/ 下
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly REPO_ROOT
# 快照输出目录，对应 $HOME
readonly SNAPSHOT="${REPO_ROOT}/machine/kde"

# 相对 $HOME 的文件清单。只收「选择与偏好」，不收缓存、账号与含密钥的布局文件。
readonly FILES=(
  .config/kdeglobals
  .config/kwinrc
  .config/kwinrulesrc
  .config/plasmarc
  .config/plasmashellrc
  .config/kcminputrc
  .config/kglobalshortcutsrc
  .config/kscreenlockerrc
  .config/ksplashrc
  .config/ksmserverrc
  .config/krunnerrc
  .config/dolphinrc
  .config/gwenviewrc
  .config/konsolerc
  .config/systemsettingsrc
  .config/powerdevilrc
  .config/kded5rc
  .config/kded6rc
  .config/kxkbrc
  .config/plasma-localerc
  .config/kiorc
  .config/kservicemenurc
  .config/filetypesrc
  .config/mimeapps.list
  .config/Kvantum/kvantum.kvconfig
  .config/fontconfig/fonts.conf
  .config/gtk-3.0/settings.ini
  .config/gtk-4.0/settings.ini
  .config/xsettingsd/xsettingsd.conf
  .config/autostart/rog-control-center.desktop
  .config/systemd/user/kvantum-follow.path
  .config/systemd/user/cava-restart.service
  .config/systemd/user/ccr-up.service
  .config/systemd/user/claude-code-proxy.service
  .config/systemd/user/qqmusic-mpris-watch.service
  .local/share/konsole/Moe\ Dark.profile
  .local/share/konsole/Moe\ Light.profile
  .local/share/konsole/Utterly\ Nord\ Light.profile
)

# 相对 $HOME 的目录清单，整体复制但排除运行时产物
readonly DIRS=(
  .config/kdedefaults
  .config/fcitx5
)

# ccr-up.service 的 ExecStart 写死了本仓库的绝对路径，换成 $HOME 后换机器可用
readonly REWRITE_HOME_FILES=(
  .config/plasmarc
  .config/kscreenlockerrc
  .config/systemd/user/ccr-up.service
)

# 复制目录时丢弃的文件名（glob），均为缓存或崩溃日志
readonly DIR_EXCLUDES=(
  crash.log
  cached_layouts
)

#######################################
# 复制单个文件进快照，保留相对 $HOME 的目录结构
# Globals:
#   SNAPSHOT
# Arguments:
#   $1 - 相对 $HOME 的路径
# Stderr: 源文件不存在时的提示
#######################################
copy_file() {
  local rel="$1"
  local src="${HOME}/${rel}"

  if [[ ! -f "${src}" ]]; then
    echo "跳过（不存在）: ~/${rel}" >&2
    return 0
  fi
  if [[ -L "${src}" ]]; then
    echo "跳过（符号链接，由仓库其他位置管理）: ~/${rel}" >&2
    return 0
  fi

  mkdir -p "${SNAPSHOT}/$(dirname "${rel}")"
  cp -p "${src}" "${SNAPSHOT}/${rel}"

  # 把写死的家目录换成 $HOME，换机器后用户名不同也能用
  if [[ " ${REWRITE_HOME_FILES[*]} " == *" ${rel} "* ]]; then
    sed -i "s|${HOME}|\$HOME|g" "${SNAPSHOT}/${rel}"
  fi

  echo "导出: ~/${rel}"
}

# ---- 导出文件 ----
copied=0
for rel in "${FILES[@]}"; do
  copy_file "${rel}" && copied=$((copied + 1))
done

# ---- 导出目录 ----
for rel in "${DIRS[@]}"; do
  src="${HOME}/${rel}"
  if [[ ! -d "${src}" ]]; then
    echo "跳过（不存在）: ~/${rel}/" >&2
    continue
  fi
  mkdir -p "${SNAPSHOT}/${rel}"
  # --delete 让已从本机移除的配置不会残留在快照里
  rsync -a --delete \
    "${DIR_EXCLUDES[@]/#/--exclude=}" \
    "${src}/" "${SNAPSHOT}/${rel}/"
  echo "导出目录: ~/${rel}/"
done

cat <<EOF

已写入 ${SNAPSHOT}
未纳入（含密钥，需在新机器重建）:
  ~/.config/plasma-org.kde.plasma.desktop-appletsrc   # 面板布局，内嵌 API key
  ~/.config/systemd/user/aria2.service               # 含 --rpc-secret
恢复时运行 machine/import-kde.sh，然后重新登录。
EOF
