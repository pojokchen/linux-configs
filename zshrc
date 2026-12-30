# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
#sl|lolcat
[ -f $HOME/.fzf.zsh ] && source $HOME/.fzf.zsh
export FZF_DEFAULT_COMMAND='fd --hidden --follow -E ".git" -E "node_modules" . /etc /home'
export FZF_DEFAULT_OPTS='--height 90% --layout=reverse --bind=alt-j:down,alt-k:up,alt-i:toggle+down --border --preview "echo {} | $HOME/.fzf_preview.sh" --preview-window=right'

_fzf_compgen_path() {
  fd --hidden --follow -E ".git" -E "node_modules" . /etc /home
}

_fzf_compgen_dir() {
  fd --type d --hidden --follow -E ".git" -E "node_modules" . /etc /home
}

fastfetch
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi
source /usr/share/nvm/init-nvm.sh
if [[ -e $HOME/.zprofile ]]; then
  source $HOME/.zprofile
fi

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to see which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="robbyrussell"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be indistinguishable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
#ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
HIST_STAMPS="yyyy-mm-dd"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git sudo history extract fzf)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"


# 为bat命令设置的环境变量
export BAT_THEME="Coldark-Cold"
export BAT_PAGING="auto"
export BAT_STYLE="default"
export MVN_HOME=/home/chenyz/Apps/maven/apache-maven-3.9.16
#export JAVA_HOME=/home/chenyz/Apps/jdk/jdk-21.0.7
export PNPM_HOME=~/.local/share/pnpm
export CLAUDE_CODE_NO_FLICKER=1
export CLAUDE_PACKAGE_MANAGER=pnpm
export PATH=$PNPM_HOME/bin/:$JAVA_HOME/bin/:$MVN_HOME/bin:~/Documents/shell/:/home/chenyz/.opentaint/install:$PATH

# Claude Code 运行期间放行 Kitty Ctrl+V，让 TUI 处理文本与图片粘贴
claude() {
  if [[ -n "${KITTY_WINDOW_ID:-}" ]]; then
    # Kitty 的 OSC 1337 用户变量用于条件快捷键，不启用 remote control
    printf '\033]1337;SetUserVar=claude=MQ==\007'
    command claude "$@"
    local claude_exit_code=$?
    printf '\033]1337;SetUserVar=claude\007'
    return $claude_exit_code
  fi

  command claude "$@"
}

#logo-ls别名
alias ls='lsd'
alias ils='lsd'
alias ila='lsd -A'
alias ill='lsd -Al'
alias ilt='lsd --tree'
alias iltd='lsd --tree --depth'
alias ilatd='lsd -A --tree --depth'
# equivalents with Git Status on by Default
alias ilsg='lsd -g'
alias ilag='lsd -Ag'
alias illg='lsd -alg'

alias cls='clear && lsd -l'
alias cl='clear'
alias clf='clear && ff'

alias df='duf'

alias du='ncdu'

alias rm='rmtrash'

alias ping='gping'

alias cat='lolcat'

alias cp='rsync -a'

alias vim='nvim'

alias fdfind='fd'

alias ff='fastfetch'

alias wgc='wg-connect.sh'
alias br='broot'
alias top='btop'

source /usr/share/zsh-theme-powerlevel10k/powerlevel10k.zsh-theme
source /usr/share/zsh/plugins/fzf-tab-source/fzf-tab.plugin.zsh

# fzf-tab 预览配置：Tab 补全时右侧显示内容
zstyle ':fzf-tab:complete:*' fzf-preview '
  if [[ -d "$realpath" ]]; then
    lsd --tree "$realpath" 2>/dev/null | head -100
  elif [[ -f "$realpath" ]]; then
    bat --style=numbers --color=always "$realpath" 2>/dev/null | head -500
  else
    # 从 fzf-tab 获取当前命令名（words[1] 是命令行第一个词，即命令）
    local cmd="${words[1]}"
    echo "📋 [$group] $word"
    [[ -n "$desc" ]] && echo "   $desc"
    echo "---"
    # 显示当前命令的 man 手册（优先中文）
    if [[ -n "$cmd" ]]; then
      man -L zh_CN "$cmd" 2>/dev/null | col -b | head -40
    fi
  fi'
zstyle ':fzf-tab:complete:*' fzf-flags '--preview-window=right:60%'
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'lsd --tree "$realpath" 2>/dev/null | head -50'

# 命令专用 Tab 补全预览（优先于上面的通用兜底）
zstyle ':fzf-tab:complete:systemctl-*:*' fzf-preview 'systemctl status "$word" 2>/dev/null | head -30'
zstyle ':fzf-tab:complete:kill:*' fzf-preview 'ps -p "$word" -o pid,ppid,user,cmd,%mem,%cpu 2>/dev/null'
zstyle ':fzf-tab:complete:pacman-*:*' fzf-preview 'pacman -Qi "$word" 2>/dev/null || pacman -Si "$word" 2>/dev/null | head -25'
zstyle ':fzf-tab:complete:journalctl-*:*' fzf-preview 'journalctl -u "$word" -n 10 --no-pager 2>/dev/null'
zstyle ':fzf-tab:complete:docker-*:*' fzf-preview '
  case $group in
    container) docker inspect "$word" 2>/dev/null | head -30 ;;
    image)     docker image inspect "$word" 2>/dev/null | head -30 ;;
    *)         docker --help 2>/dev/null | head -20 ;;
  esac'
zstyle ':fzf-tab:complete:git-checkout:*' fzf-preview 'git log --oneline --graph "$word" 2>/dev/null | head -30'
zstyle ':fzf-tab:complete:git-(add|diff|restore):*' fzf-preview 'git diff "$word" 2>/dev/null | bat --color=always -l diff 2>/dev/null | head -100'

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# zoxide — 智能目录跳转（替换 z）
[[ -x "$(command -v zoxide)" ]] && eval "$(zoxide init zsh)"

source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh


#[ ! -f "$HOME/.x-cmd.root/X" ] || . "$HOME/.x-cmd.root/X" # boot up x-cmd.

# ============================================
# SSH & 工具交互式集成
# 所有操作通过 fzf 选择完成，无需记忆命令
# ============================================

# --- Kitty 工具别名 ---
alias imgcat='kitty +kitten icat'
alias diffv='kitty +kitten diff'
alias hints='kitty +kitten hints'
alias kitty-theme='kitty +kitten themes'
alias ktransfer='kitten transfer'

# --- 内部：列出所有可 SSH 主机 ---
__sshc_list_hosts() {
  {
    # 解析 ~/.ssh/config：提取 Host 别名及其 User 字段
    if [[ -f ~/.ssh/config ]]; then
      awk '
        BEGIN { IGNORECASE=1 }
        $1=="Host" {
          if(host!="" && host!~/\*/ && host!~/\?/) {
            if(user!="") {
              sub(/^[^@]+@/, "", host)  # 避免 user@user@host
              print user "@" host
            } else { print host }
          }
          host=""; user=""
          for(i=2;i<=NF;i++) if($i!~/[*?]/) { host=$i; break }
        }
        $1=="User" && host!="" { user=$2 }
        END {
          if(host!="" && host!~/\*/ && host!~/\?/) {
            if(user!="") {
              sub(/^[^@]+@/, "", host)
              print user "@" host
            } else { print host }
          }
        }
      ' ~/.ssh/config
    fi
    # known_hosts 作为补充（纯 IP/域名），排除已在 config 中以 user@host 形式出现的主机
    [[ -f ~/.ssh/known_hosts ]] && awk '{h=$1; gsub(/\[.*\]|[ ,].*/,"",h); if(h!="") print h}' ~/.ssh/known_hosts 2>/dev/null
  } | awk '
    {
      hostpart = $0
      sub(/.*@/, "", hostpart)  # 提取 @ 后面的裸主机名
      if (!seen[$0]++) {
        if ($0 == hostpart && covered[hostpart]) next  # 裸主机名已在 user@host 中出现过则跳过
        covered[hostpart] = 1
        print
      }
    }
  '
}

# --- 内部：添加主机到 ~/.ssh/config ---
__sshc_add_to_config() {
  local host=$1
  local user_part="" hostname_part="$host"
  if [[ "$host" == *@* ]]; then
    user_part="${host%%@*}"
    hostname_part="${host#*@}"
  fi

  local default_alias="$hostname_part"
  read "alias_name?别名 (默认=$default_alias): "
  alias_name=${alias_name:-$default_alias}
  read "port?端口 (默认=22): "
  port=${port:-22}

  {
    echo ""
    echo "Host $alias_name"
    echo "    HostName $hostname_part"
    [[ -n "$user_part" ]] && echo "    User $user_part"
    [[ "$port" != "22" ]] && echo "    Port $port"
  } >> ~/.ssh/config
  echo "✓ 已保存 $alias_name → $hostname_part"
}

# --- 内部：确保主机名带有用户名 ---
__sshc_ensure_user() {
  local host=$1
  if [[ "$host" != *@* ]]; then
    local user
    read "user?用户名 (默认=root): "
    user=${user:-root}
    echo "$user@$host"
  else
    echo "$host"
  fi
}

# --- 内部：检测并配置免密登录（连接前，仅执行一次） ---
__sshc_ensure_keyless() {
  local host=$1
  # 使用独立 ControlPath 检测密钥认证是否已生效
  if ssh -o PasswordAuthentication=no -o BatchMode=yes -o ConnectTimeout=3 \
         -o StrictHostKeyChecking=accept-new -o ControlPath=none \
         "$host" true 2>/dev/null; then
    return 0  # 已免密，静默跳过
  fi
  echo ""
  echo "🔑 $host 尚未配置免密登录"
  read "yn?配置免密登录（ssh-copy-id）？(Y/n): "
  if [[ "$yn" != "n" && "$yn" != "N" ]]; then
    ssh-copy-id "$host" && echo "✓ 密钥已上传，本次及以后连接无需密码"
  fi
}

# --- 内部：保存到 ~/.ssh/config（连接后，仅一次） ---
__sshc_save_to_config() {
  local host=$1
  local config_host=$(echo "$host" | sed 's/.*@//')
  if [[ -f ~/.ssh/config ]] && grep -qi "^[[:space:]]*[Hh][Oo][Ss][Tt][[:space:]]\+$config_host\b" ~/.ssh/config; then
    return 0
  fi
  echo ""
  read "yn?将 $host 保存到 ~/.ssh/config？(Y/n): "
  [[ "$yn" != "n" && "$yn" != "N" ]] && __sshc_add_to_config "$host"
}

# --- 内部：kitty-tools 安装（仅 ksshc） ---
__sshc_kitty_setup() {
  local host=$1
  echo ""
  read "yn?在远程安装 kitty-tools（终端看图）？(y/n): "
  if [[ "$yn" == "y" ]]; then
    ssh "$host" "command -v pacman && sudo pacman -S --noconfirm kitty 2>/dev/null || command -v apt && sudo apt install -y kitty-tools 2>/dev/null || echo '请手动安装: https://sw.kovidgoyal.net/kitty/binary/'"
  fi
}

# --- 内部：选择 SSH 主机（fzf 交互） ---
__sshc_pick_host() {
  local new_opt="→ 连接到新服务器..."
  local host
  host=$({ echo "$new_opt"; __sshc_list_hosts; } | fzf \
    --preview 'h={}; h="${h#*@}"; { echo "--- SSH 解析配置 ($h) ---"; ssh -G "$h" 2>/dev/null | grep -iE "^(user |hostname |port |identityfile )" || echo "无法解析"; }' \
    --preview-window="right:50%" \
    --header "Enter=连接 | Esc=取消 | 右侧显示解析后的用户/主机/端口" \
    --prompt "选择服务器 > ") || return
  [[ -z "$host" ]] && return

  if [[ "$host" == "$new_opt" ]]; then
    read "host?输入 user@host: "
    echo "$host"
  else
    echo "$host" | awk '{print $1}'
  fi
}

# --- SSH 连接（统一入口：Tab补全/Enter选择 走相同逻辑） ---
__sshc_connect() {
  local connector=$1 host
  shift

  if [[ $# -gt 0 ]]; then
    host="${@[$#]}"
    [[ "$host" == -* ]] && host=""  # 最后参数是选项则回退
  fi

  if [[ -z "$host" ]]; then
    host=$(__sshc_pick_host) || return
  fi
  [[ -z "$host" ]] && return

  # 统一：确保 user@host（Tab 补全进来的也需要）
  host=$(__sshc_ensure_user "$host")
  [[ -z "$host" ]] && return

  # 统一：连接前检测免密（仅当密钥未配置时提示）
  __sshc_ensure_keyless "$host"

  # 连接（用修改后的 host 替换原命令行中的主机部分）
  if [[ $# -gt 0 && "${@[$#]}" != -* ]]; then
    if [[ $# -gt 1 ]]; then
      ${=connector} "${@:1:$#-1}" "$host"
    else
      ${=connector} "$host"
    fi
  else
    ${=connector} "$host"
  fi
  local ret=$?
  [[ $ret -ne 0 ]] && return $ret

  # 统一：连接后保存到 config
  __sshc_save_to_config "$host"

  # kitty 模式：安装远程 kitty-tools
  if [[ "$connector" == "kitten ssh" ]]; then
    __sshc_kitty_setup "$host"
  fi

  return $ret
}

sshc()  { __sshc_connect "ssh" "$@"; }
ksshc() { __sshc_connect "kitten ssh" "$@"; }

# sshc/ksshc 的 Tab 补全：直接读取 SSH 主机列表
_sshc_comp() {
  local -a hosts
  hosts=(${(f)"$(__sshc_list_hosts 2>/dev/null)"})
  _describe 'SSH host' hosts
}
compdef _sshc_comp sshc ksshc

# --- tmux 持久化工作区（Ctrl+T） ---
__tmux_attach_local() {
  local session=$1
  if [[ -n "$TMUX" ]]; then
    tmux switch-client -t "$session"
  else
    tmux attach-session -t "$session"
  fi
}

__tmux_local_main() {
  if tmux has-session -t main 2>/dev/null; then
    __tmux_attach_local main
  elif [[ -n "$TMUX" ]]; then
    tmux new-session -d -s main && tmux switch-client -t main
  else
    tmux new-session -s main
  fi
}

__tmux_pick_local() {
  local session
  session=$(tmux list-sessions -F '#{session_name}' 2>/dev/null | fzf \
    --preview 'tmux list-windows -t {} -F "#{window_index}: #{window_name}  #{pane_current_path}" 2>/dev/null' \
    --preview-window='right:55%' \
    --header 'Enter=进入会话 | Esc=取消' \
    --prompt '本地 tmux > ') || return
  [[ -n "$session" ]] && __tmux_attach_local "$session"
}

__tmux_new_named() {
  local session
  read "session?会话名称: "
  [[ -z "$session" ]] && return
  if [[ ! "$session" =~ '^[[:alnum:]_.-]+$' ]]; then
    echo "会话名称只能包含字母、数字、点、下划线和短横线"
    return 1
  fi

  if tmux has-session -t "$session" 2>/dev/null; then
    __tmux_attach_local "$session"
  elif [[ -n "$TMUX" ]]; then
    tmux new-session -d -s "$session" && tmux switch-client -t "$session"
  else
    tmux new-session -s "$session"
  fi
}

__tmux_remote_main() {
  local host
  host=$(__sshc_pick_host) || return
  [[ -z "$host" ]] && return
  ssh -t "$host" 'command -v tmux >/dev/null || { echo "远程主机尚未安装 tmux"; exit 127; }; exec tmux new-session -A -s main'
}

__tmux_pick_remote() {
  local host session remote_cmd
  host=$(__sshc_pick_host) || return
  [[ -z "$host" ]] && return

  session=$(ssh "$host" "tmux list-sessions -F '#{session_name}' 2>/dev/null" | fzf \
    --header "服务器: $host | Enter=进入会话 | Esc=取消" \
    --prompt '远程 tmux > ') || return
  [[ -z "$session" ]] && return

  printf -v remote_cmd 'exec tmux attach-session -t %q' "$session"
  ssh -t "$host" "$remote_cmd"
}

tmux-workspace() {
  if ! command -v tmux >/dev/null 2>&1; then
    echo "未安装 tmux，请先执行: sudo pacman -S tmux"
    return 127
  fi

  local choice
  choice=$(printf '%s\n' \
    '1  📌 本地 tmux    创建/恢复 main 会话' \
    '2  📋 本地 tmux    选择已有会话' \
    '3  ➕ 本地 tmux    新建命名会话' \
    '4  🌐 远程 tmux    选择服务器并创建/恢复 main' \
    '5  🖥️  远程 tmux    选择服务器及已有会话' \
  | fzf --preview '' \
    --header '↑↓=选择 | Enter=执行 | Esc=返回普通终端' \
    --prompt 'tmux 工作区 > ') || return

  case "${choice%% *}" in
    1) __tmux_local_main ;;
    2) __tmux_pick_local ;;
    3) __tmux_new_named ;;
    4) __tmux_remote_main ;;
    5) __tmux_pick_remote ;;
  esac
}

__tmux_workspace_widget() {
  zle -I
  tmux-workspace
  zle reset-prompt
}
zle -N __tmux_workspace_widget
bindkey '^T' __tmux_workspace_widget

# --- 文件传输工具 ---
scpt() {
  if [[ -n "$SSH_CONNECTION" ]]; then
    echo "⚠️  当前在远程服务器上，scpt 需要在本地终端使用"
    echo "   Kitty: 按 Ctrl+Shift+Enter 开新窗口（本地）→ 执行 scpt"
    echo "   其他终端: 开新标签页 → sshc 连接后 → scpt"
    return
  fi

  if [[ "$1" == "-d" ]]; then
    __scpt_download
  elif [[ "$1" == "-h" ]]; then
    echo "用法: scpt           交互式上传文件到远程"
    echo "      scpt -d        交互式从远程下载文件"
    echo "      scpt 文件 目标 直接传输 (rsync)"
  elif [[ $# -eq 2 ]]; then
    rsync -avP "$1" "$2"
  else
    __scpt_upload
  fi
}

__scpt_upload() {
  local files host remote_path
  files=$(fd --type f . | fzf --multi \
    --preview 'bat --style=numbers --color=always {} 2>/dev/null | head -200' \
    --prompt "选择文件 (Tab=多选) > ") || return
  [[ -z "$files" ]] && return

  host=$(__sshc_pick_host) || return
  [[ -z "$host" ]] && return

  read "remote_path?远程目录 (默认 ~/): "
  remote_path=${remote_path:-~/}

  echo "$files" | while read f; do
    rsync -avP "$f" "$host:$remote_path/"
  done
  echo "✓ 传输完成"
}

__scpt_download() {
  local host remote_path local_path
  host=$(__sshc_pick_host) || return
  [[ -z "$host" ]] && return

  read "remote_path?远程文件路径: "
  [[ -z "$remote_path" ]] && return

  read "local_path?保存到本地目录 (默认 .): "
  local_path=${local_path:-.}

  rsync -avP "$host:$remote_path" "$local_path/"
  echo "✓ 下载完成"
}

# --- SSH 隧道向导 ---
ssht() {
  local choice
  choice=$(printf "%s\n" \
    "🔒 本地端口转发    远程服务→本机" \
    "🌐 SOCKS5 代理     远程服务器代理上网" \
    "🚀 跳板机连接      跳板机→内网" \
    "↩  远程端口转发    本机服务→远程" \
  | fzf --preview "" --header "↑↓=选择 | Enter=继续 | Esc=退出" --prompt "隧道 > ") || return

  case "$choice" in
    *本地*) __ssht_local ;;
    *SOCKS*) __ssht_socks ;;
    *跳板机*) __ssht_jump ;;
    *远程*) __ssht_remote ;;
  esac
}

__ssht_local() {
  echo "━━━ 本地端口转发 ━━━"
  echo "远程服务 → 本机 localhost 端口"
  read "lport?本机端口: "
  read "rhost?远程目标地址: "
  read "rport?远程目标端口: "
  read "srv?SSH 服务器 (user@host): "
  echo ""
  echo "执行: ssh -L $lport:$rhost:$rport $srv"
  read "yn?确认执行? (y/n): " && [[ "$yn" == "y" ]] || return
  echo "隧道已建立，按 Ctrl+C 关闭"
  ssh -L "$lport:$rhost:$rport" "$srv"
}

__ssht_socks() {
  echo "━━━ SOCKS5 代理 ━━━"
  echo "本地建立 SOCKS5 代理，流量通过远程服务器转发"
  read "port?本机端口 (默认 1080): "
  port=${port:-1080}
  read "srv?SSH 服务器 (user@host): "
  echo ""
  echo "执行: ssh -D $port $srv"
  echo "浏览器设置 → 代理 → SOCKS5 → 127.0.0.1:$port"
  read "yn?确认执行? (y/n): " && [[ "$yn" == "y" ]] || return
  echo "SOCKS 代理已建立，按 Ctrl+C 关闭"
  ssh -D "$port" "$srv"
}

__ssht_jump() {
  echo "━━━ 跳板机连接 ━━━"
  echo "通过跳板机 SSH 连到内网服务器"
  read "jump?跳板机 (user@host): "
  read "target?目标 (user@host): "
  echo ""
  echo "执行: ssh -J $jump $target"
  read "yn?确认执行? (y/n): " && [[ "$yn" == "y" ]] || return
  ssh -J "$jump" "$target"
}

__ssht_remote() {
  echo "━━━ 远程端口转发 ━━━"
  echo "本机服务 → 远程服务器端口"
  read "rport?远程端口: "
  read "lport?本机端口: "
  read "lhost?本机地址 (默认 localhost): "
  lhost=${lhost:-localhost}
  read "srv?SSH 服务器 (user@host): "
  echo ""
  echo "执行: ssh -R $rport:$lhost:$lport $srv"
  echo "在远程服务器访问 localhost:$rport 即本机服务"
  read "yn?确认执行? (y/n): " && [[ "$yn" == "y" ]] || return
  ssh -R "$rport:$lhost:$lport" "$srv"
}

# --- 全局工具箱 ---
t() {
  local choice
  choice=$(printf "%s\n" \
    "⚡ SSH 连接      交互式选择主机连接" \
    "🌿 Kitty SSH     使用 Kitty 特性的 SSH 连接" \
    "🔒 SSH 隧道      端口转发/SOCKS/跳板机向导" \
    "📁 文件传输      上传/下载文件到远程服务器" \
    "🖼 看图          选择图片在终端显示" \
    "📊 文件对比      选两个文件对比差异" \
    "🎨 Kitty 主题    切换配色方案" \
    "📦 推荐安装      安装 tmux/btop/lazygit/yazi" \
    "📖 使用说明      查看所有快捷键和工具用法" \
  | fzf --preview "" --header "↑↓=选择 | Enter=执行 | Esc=退出" --prompt "工具箱 > ") || return

  case "$choice" in
    *"Kitty SSH"*)   ksshc ;;
    *"SSH 连接"*)    sshc ;;
    *"SSH 隧道"*)    ssht ;;
    *文件传输*)      scpt ;;
    *看图*)          local f=$(fd -e jpg -e jpeg -e png -e gif -e svg -e webp -e bmp -e tiff . | fzf --preview 'bat --style=numbers --color=always {} 2>/dev/null | head -100' --prompt "选择图片 > "); [[ -n "$f" ]] && imgcat "$f" ;;
    *文件对比*)      local f1=$(fd --type f . | fzf --preview 'bat --style=numbers --color=always {} 2>/dev/null | head -200' --prompt "选择文件1 > "); local f2=$(fd --type f . | fzf --preview 'bat --style=numbers --color=always {} 2>/dev/null | head -200' --prompt "选择文件2 > "); [[ -n "$f1" && -n "$f2" ]] && diffv "$f1" "$f2" ;;
    *"Kitty 主题"*)  kitty-theme ;;
    *推荐安装*)      __t_install ;;
    *使用说明*)      __t_help ;;
  esac
}

__t_help() {
  echo ""
  echo "━━━ 可用命令速查 ━━━"
  echo ""
  echo "连接管理:"
  echo "  sshc              SSH 交互式连接管理器"
  echo "  ksshc             Kitty SSH 交互式连接管理器"
  echo "  ssht              SSH 隧道向导"
  echo ""
  echo "文件传输:"
  echo "  scpt              交互式上传文件到远程"
  echo "  scpt -d           交互式从远程下载文件"
  echo "  scpt 文件 user@host:路径  直接传输"
  echo ""
  echo "远程中传文件:"
  echo "  Kitty: Ctrl+Shift+Enter 开新窗(本地) → scpt"
  echo "  其他: 开新终端标签 → sshc 连上 → scpt"
  echo ""
  echo "查看与编辑:"
  echo "  imgcat <文件>     Kitty 终端显示图片"
  echo "  diffv <文件1> <文件2>  差异对比"
  echo "  hints             键盘选取屏幕上的任意内容"
  echo ""
  echo "系统:"
  echo "  kitty-theme       切换 Kitty 配色"
  echo "  ktransfer         通过 SSH 通道传文件"
  echo "  t                 打开本工具箱菜单"
  echo ""
  echo "SSH 优化: 已启用连接复用 (ControlMaster)，第二次连接秒开"
  echo "SSH 保持: 每 60 秒心跳，防止空闲断开"
  echo ""
  read "?按 Enter 返回"
}

__t_install() {
  local suggestions=()
  for tool in tmux btop lazygit yazi; do
    which "$tool" &>/dev/null || suggestions+=("$tool")
  done

  if [[ ${#suggestions} -eq 0 ]]; then
    echo "✓ 所有推荐工具已安装"
    read "?按 Enter 返回"
    return
  fi

  local selected
  selected=$(printf "%s\n" "${suggestions[@]}" | fzf --header "Tab=多选 | Enter=安装 | Esc=取消（先选再按Enter）" --multi)
  [[ -z "$selected" ]] && return

  echo "执行: sudo pacman -S $selected"
  read "yn?确认安装? (y/n): "
  [[ "$yn" == "y" ]] && sudo pacman -S $selected
}

source /home/chenyz/.config/broot/launcher/bash/br
#compdef pnpm
###-begin-pnpm-completion-###
if type compdef &>/dev/null; then
  _pnpm_completion () {
    local reply
    local si=$IFS

    IFS=$'\n' reply=($(COMP_CWORD="$((CURRENT-1))" COMP_LINE="$BUFFER" COMP_POINT="$CURSOR" SHELL=zsh pnpm completion-server -- "${words[@]}"))
    IFS=$si

    if [ "$reply" = "__tabtab_complete_files__" ]; then
      _files
    else
      _describe 'values' reply
    fi
  }
  # When called by the Zsh completion system, this will end with
  # "loadautofunc" when initially autoloaded and "shfunc" later on, otherwise,
  # the script was "eval"-ed so use "compdef" to register it with the
  # completion system
  if [[ $zsh_eval_context == *func ]]; then
    _pnpm_completion "$@"
  else
    compdef _pnpm_completion pnpm
  fi
fi
###-end-pnpm-completion-###

autoload -U compinit; compinit
export PATH="$HOME/.local/bin:$PATH"
