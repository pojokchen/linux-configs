# 主题与桌面配置

本仓库按**资源类型**分类存放 KDE/终端主题资源，并通过符号链接部署到 `$HOME`。
修改仓库文件即等于修改本机生效配置；反之，通过 GUI 改动这些文件也会直接反映到仓库。

第三方来源与许可证见 [`THIRD-PARTY.md`](THIRD-PARTY.md)。

## 目录布局

```
linux-configs/
├─ zshrc / p10k.zsh / fzf.zsh    # Shell 配置
├─ shells/                        # Shell 辅助脚本
├─ kitty/                         # Kitty 终端配置
├─ konsole/                       # Konsole profile 与配色
├─ kvantum/                       # Kvantum (Qt 样式) 主题
├─ fcitx5/mellow-themes/          # fcitx5 输入法皮肤
├─ aurorae/                       # 窗口装饰 (Aurorae)
├─ color-schemes/                 # KDE 配色方案
├─ kate/                          # Kate 编辑器主题
├─ plasma/
│   ├─ desktoptheme/              # Plasma 桌面主题
│   ├─ look-and-feel/             # 全局主题
│   └─ wallpapers/                # 壁纸
├─ sddm/                          # SDDM 登录主题源文件
├─ aria2.conf
└─ microsoft-edge-stable-flags.conf
```

## 已部署的符号链接

| 本机路径 | 仓库目标 |
|---|---|
| `~/.zshrc` | `zshrc` |
| `~/.p10k.zsh` | `p10k.zsh` |
| `~/.fzf.zsh` | `fzf.zsh` |
| `~/.fzf_preview.sh` | `shells/fzf_preview.sh` |
| `~/.config/kitty` | `kitty/` |
| `~/.aria2/aria2.conf` | `aria2.conf` |
| `~/.config/microsoft-edge-stable-flags.conf` | `microsoft-edge-stable-flags.conf` |
| `~/.local/share/konsole/*.colorscheme` (Moe / Utterly Nord 系列) | `konsole/` |
| `~/.config/Kvantum/{Moe,MoeDark,Utterly-Nord,Utterly-Nord-Light}` | `kvantum/` |
| `~/.local/share/aurorae/themes/{Moe,MoeDark}` | `aurorae/` |
| `~/.local/share/aurorae/themes/Utterly-Round-{Dark,Light}` | `aurorae/` |
| `~/.local/share/color-schemes/{Moe,MoeDark,MoeSakuraNight,UtterlyNord,UtterlyNordLight}.colors` | `color-schemes/` |
| `~/.local/share/plasma/desktoptheme/{Moe,Moe-Dark,Utterly-Round}` | `plasma/desktoptheme/` |
| `~/.local/share/plasma/look-and-feel/{Moe,Moe-Dark,Utterly-Nord,Utterly-Nord-Light}` | `plasma/look-and-feel/` |
| `~/.local/share/wallpapers/{Moe,MoeDark,Moe-DarkSouls,Utterly-Nord}` | `plasma/wallpapers/` |
| `~/.local/share/fcitx5/themes/{kwinblur-,}mellow-*`（20 个） | `fcitx5/mellow-themes/` |

## 未纳入仓库的内容

### 需要单独安装的资源

- **Tela Circle Nord 图标**（`~/.local/share/icons/Tela-circle-nord{,-light,-dark}`）
  文件量上万，不入库。安装方式：

  ```shell
  git clone https://github.com/vinceliuice/Tela-circle-icon-theme.git
  cd Tela-circle-icon-theme
  ./install.sh -c nord        # -c 圆形文件夹，nord 配色
  ```

- **SDDM 登录主题**（`/usr/share/sddm/themes/Utterly-Nord`）
  系统路径，需 root 安装。源文件已存于 `sddm/Utterly-Nord/`，部署方式：

  ```shell
  sudo cp -r sddm/Utterly-Nord /usr/share/sddm/themes/
  ```

### 有意不纳管的选择器与状态文件

以下文件会被 KDE/Kvantum/Konsole 的图形界面随时改写，纳管后每次在 GUI 中切换都会让仓库变脏，
因此**保留在本机、不入库**：

`~/.config/kdeglobals`、`plasmarc`、`kwinrc`、`kcminputrc`、`ksplashrc`、`konsolerc`、
`~/.config/Kvantum/kvantum.kvconfig`、`~/.config/fcitx5/*`

**Konsole profile 同理，不建软链。** 实测 Konsole 会在运行期间实时回写 profile 文件
（例如改配色后几秒内文件即被更新）。若把 `~/.local/share/konsole/*.profile` 做成指向仓库的软链，
Konsole 会直接改写仓库内容。因此：

- **配色方案**（`*.colorscheme`）是静态资源 → 建软链，由仓库维护；
- **profile**（`*.profile`）→ 本机保留真实文件，仓库中只存一份快照供参考，
  两者可能随时间产生差异，属预期行为。

> 注意：profile 中的 `ColorScheme` 值必须与配色**文件名（去掉 `.colorscheme`）**完全一致。
> 实测 `Layan.profile` 用 `ColorScheme=Layan` 而 `Layan.colorscheme` 的
> `Description` 是 `Layan-Dark`，二者不同仍能生效 —— 说明 Konsole 按**文件名**解析，
> 而非文件内的 `Description`。

### 本机安装但未入库的第三方主题

这些是从 KDE Store 等渠道下载的第三方主题，本机在用但不在仓库维护范围：

- 窗口装饰：`Blur-Glassy-*`、`Magna-*`、`summaculate-*`
- 全局主题：`a2n.kuro`、`WUNYAn-klassy-6`、`Blur-Glassy-Light-Global-6`
- Plasma 桌面主题：`Vivid-Dark-Plasma`
- 配色方案：`AritimDark.colors`、`AritimLight.colors`、`BlurGlassy.colors`

## 已知差异

- `plasma/wallpapers/MoeDark-DarkSouls/` 来自旧仓库 moe-dark 上游，本机**未安装**；
  与本机在用的 `Moe-DarkSouls/` 是**不同壁纸**（名称与图像均不同），两者都保留。
- `konsole/MoeDark.profile` 是旧命名，本机实际使用的是 `Moe Dark.profile`。
  两者都在仓库中保留。

## 主题切换备忘

- **Kvantum**：`kvantummanager --set <主题名>`
- **Konsole 配色**：只能链接静态配色文件，profile 由本机管理（见上文说明）
- **Plasma 配色**：`plasma-apply-colorscheme <方案名>`
- 切换全局主题建议用「系统设置 → 全局主题」，会同时套用配色、装饰、图标与壁纸。
