# 主题与桌面配置

本仓库按**资源类型**分类存放 KDE/终端主题资源，并通过符号链接部署到 `$HOME`。
修改仓库文件即等于修改本机生效配置；反之，通过 GUI 改动这些文件也会直接反映到仓库。

第三方来源与许可证见 [`THIRD-PARTY.md`](THIRD-PARTY.md)。
换机器时的软件包清单、KDE 配置快照与系统级配置记录见 [`machine/README.md`](machine/README.md)。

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
| `~/.local/share/org.kde.syntax-highlighting/themes/*.theme` | `kate/` |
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

## Kate 透明主题与自动跟随

### Kate 有两套互不相干的配色

排查 Kate 外观问题时先分清这两套，否则容易误判：

| | 控制什么 | 存哪里 | 怎么改 |
|---|---|---|---|
| **Window Color Scheme** | 整个应用界面：设置对话框、菜单、工具栏、侧边栏 | `katerc` 的 `[UiSettings] ColorScheme` | Kate 菜单 View → Window Color Scheme |
| **Color Theme** | 只有编辑器正文区（语法高亮与编辑器背景） | `katerc` 的 `[KTextEditor Renderer] Color Theme` | 设置 → 配色主题 |

`[UiSettings] ColorScheme` 为空表示**跟随系统配色方案**（`KColorSchemeManager` 头文件：
“Passing an empty id activates the system scheme”）。若它被设成某个暗色方案，
Kate 界面就会整体变黑，**与编辑器主题无关**。

> 换言之：设置对话框背景发黑，先查 `[UiSettings] ColorScheme`；
> 编辑器正文区发黑，才查配色主题的 `BackgroundColor`。

### 颜色格式

KSyntaxHighlighting 主题的颜色一律是 **`#AARRGGBB`（alpha 在前）**，见
`syntax-highlighting/src/lib/themedata.cpp`：

```cpp
// Valid colors are only in hex format: #aarrggbb.
const QColor color(str);
return color.isValid() ? color.rgba() : unsetColor;
```

所以「透明」= `BackgroundColor` 写成 `#00RRGGBB`（alpha=00），而不是省略 alpha 的
`#RRGGBB`（那是不透明）。

### 为什么需要「接管内置主题名」

Kate 的「跟随系统配色（Follow System Color Scheme）」走的是精确颜色匹配
（`ktexteditor/src/utils/kateconfig.cpp` + `syntax-highlighting/src/lib/repository.cpp`）：

```cpp
m_schema = repository().themeForPalette(qGuiApp->palette()).name();   // 自动模式
```

```cpp
const auto background = theme.editorColor(Theme::EditorColorRole::BackgroundColor);
if (background == base.rgb()) { ... }        // base.rgb() 把 alpha 强制为 255
...
return defaultTheme(base.lightness() < 128 ? DarkTheme : LightTheme);  // "Breeze Dark"/"Breeze Light"
```

`base.rgb()` 恒为 `0xFFRRGGBB`，而透明主题的 alpha 是 `0x00`，**永远匹配不上**，
于是必然回落到内置的 `Breeze Dark` / `Breeze Light`。

本仓库的做法是**借道这个回落**：把透明主题改名为内置名并按 `revision` 覆盖它们。

| 仓库文件 | `metadata.name` | `revision` | 作用 |
|---|---|---|---|
| `kate/Breeze Dark.theme` | `Breeze Dark` | 13 | 深色模式的回落目标（内置为 12，被覆盖） |
| `kate/Breeze Light.theme` | `Breeze Light` | 13 | 浅色模式的回落目标（内置为 11，被覆盖） |
| `kate/Nord.theme` | `Nord` | 13 | 影子主题：内置 Nord 背景恰为 `#2e3440`，会抢先精确匹配，必须抹掉 |
| `kate/Atom One Dark Transparent.theme` | `Atom One Dark Transparent` | 13 | 同内容的别名，仅供手动选择 |
| `kate/Atom One Light Transparent.theme` | `Atom One Light Transparent` | 13 | 同上 |

覆盖规则（`repository.cpp` 的 `addTheme`）：同名主题只有在**新 revision 更高**时才替换。
文件系统主题先于内置资源加载，所以提高 `revision` 即可稳定覆盖。

那两个 `Atom One * Transparent` 是为了保留原主题名而额外放的同内容副本。
它们背景 alpha=00，**永远不会被精确匹配**，因此不会干扰自动选择，可以放心共存。
改配色时这两组内容需要同步（`Breeze *` 供自动回落，`Atom One *` 供手动挑选）。

实测结果（`themeForPalette` 直接调用）：

```
DARK   Base=#2e3440  ->  theme='Breeze Dark'    bg=#00282c34
LIGHT  Base=#eceff4  ->  theme='Breeze Light'   bg=#00fafafa
```

### 透明化要覆盖的不止主背景

`editor-colors` 里多个角色都是**背景类**，只改 `BackgroundColor` 会在别处留下不透明色块：

| 角色 | 作用 | 未处理时的表现 |
|---|---|---|
| `BackgroundColor` | 编辑正文区 | 整块实色底 |
| `IconBorder` | **行号栏 / 图标边栏** | 左侧一条实色竖条 |
| `TemplateBackground` | 代码片段背景 | 片段区域一块实色 |

> 浅色主题最初只改了 `BackgroundColor`（且写成 `#000000`，是不透明黑），
> `IconBorder` 仍是 `#fafafa`，于是浅色模式下左侧行号栏是一条白的。

### 背景带 alpha 会被叠加两次

Kate 对**文档里存在的行**会把同一块背景填两次：`kateviewinternal.cpp` 先整行填一次，
紧接着 `KateRenderer::paintTextLineBackground` 又填一次；而**最后一行以下**
只走另一条分支填一次。半透明色按 alpha 累积，两次叠加后的不透明度是 `1-(1-a)²`：

| alpha | 存在行（2 次） | 最后一行以下（1 次） | 落差 |
|---|---|---|---|
| `10` | 12.2% | 6.3% | 5.9 pp |
| `30` | 34.1% | 18.8% | 15.3 pp |
| **`45`（当前）** | **46.8%** | **27.1%** | **19.7 pp** |
| `55` | 55.6% | 33.3% | 22.2 pp |
| `B0` | 90.4% | 69.0% | 21.4 pp |
| `FF` | 100% | 100% | 0 |

所以 alpha 越高，存在行越像"实心白板"、与空白区差别越大；alpha 越低两处越接近
（整块越接近纯粹的模糊壁纸），但文字对比度也越差。落差在 `a≈0.5` 附近最大。

当前取值 **`45`（约 27% 不透明）**：

| | 值 |
|---|---|
| 深色 | `#45282c34` / `#451d2226` / `#4531363b` |
| 浅色 | `#45fafafa` / `#45fafafa` / `#45e8e8e8` |

**调透明度**用脚本，不用手工改 12 处：

```shell
kate/set-alpha.sh 45    # 约 27% 不透明
```

它会把两份来源文件的 `BackgroundColor` / `IconBorder` / `TemplateBackground`
一并改掉，打印叠加换算，并自动调用 `sync-alias.sh`。取 `FF` 时落差归零但完全不透壁纸；
`FF` 也不会破坏自动切换——精确匹配要求 RGB 同时等于调色板基色，而 `#fafafa` ≠ `#eceff4`。

### 改配色只需改一处

主题名取自**文件内容**的 `metadata.name`，不是文件名（见 `themedata.cpp`），
所以 `Breeze *` 与 `Atom One * Transparent` 必须是两个文件，**无法用软链接合并**。

以 `Breeze Dark.theme` / `Breeze Light.theme` 为唯一来源，改完后执行：

```shell
kate/sync-alias.sh
```

它据此生成两份别名（只改 `metadata.name`），幂等，未变化时会提示"未变化"。

> `Breeze Dark` / `Breeze Light` 这两个名字**不能改也不能删**——它们是
> `themeForPalette()` 回落时按名查找的目标，改名或删除会让自动明暗切换失效。

### 前提与风险

- 依赖**当前调色板基色**：深色 `#2e3440`（Kvantum `Utterly-Nord` 的 `base.color`
  与配色方案 `UtterlyNord` 的 View 背景一致）。**换 Kvantum 主题或配色方案后**，
  基色可能恰好等于某个内置主题的背景色，从而绕过回落、选中那个内置主题。
  遇到此情况，按同样的办法再补一个影子主题即可。
- `Nord.theme` 会**全局**覆盖内置 Nord（对 Kate、KDevelop 等所有 KSyntaxHighlighting 应用生效）。
- `originals/` 保存的是改造前的原始自定义主题，不参与链接，仅作留档。

### 生效方式

KTextEditor 与 Kate **都不监听** `katerc`，改完配置必须**重启 Kate**。

## 全局主题自动切换会覆盖什么

`kdeglobals` 里的自动切换配置：

```ini
[KDE]
AutomaticLookAndFeel=true
DefaultDarkLookAndFeel=Utterly-Nord
DefaultLightLookAndFeel=Utterly-Nord-Light
```

执行者是 kded 模块 `lookandfeelautoswitcher`（源码在 plasma-workspace 的
`kcms/lookandfeel/kded/lookandfeelautoswitcher.cpp`），它调用：

```cpp
const KLookAndFeelManager::Contents selection = KLookAndFeelManager::AppearanceSettings;
manager.save(package, selection);
```

`AppearanceSettings` 展开后是：

```
Colors | WidgetStyle | WindowDecoration | Icons | PlasmaTheme | Cursors
| Fonts | WindowSwitcher | SplashScreen | Wallpaper | BorderSize
```

**含 `Icons` 与 `Cursors`**。而 `save()` 实际只应用「主题包提供的内容 ∩ 该 mask」
（由 `packageContents()` 判定），所以只要主题包的 `contents/defaults` 里写了
`[kdeglobals][Icons] Theme=` 或 `[kcminputrc][Mouse] cursorTheme=`，切换时就会生效。

关键在写入方式（`writeNewDefaults()`）：

```cpp
defaultGroup.writeEntry(key, value, writeFlags);   // 先写进 kdedefaults
if (m_mode == Mode::Apply) {
    group.revertToDefault(key, writeFlags);        // 再删掉用户配置里的显式条目
}
```

`revertToDefault()` 是**删除**用户配置里那一项，让它回落到默认值。也就是说
单独设的图标/指针不是"被覆盖"，而是**你配置里的条目直接消失**。

> 所以把 `plasma/look-and-feel/Utterly-Nord*/contents/defaults` 里的
> `[kdeglobals][Icons] Theme=` 与 `[kcminputrc][Mouse] cursorTheme=` 改成你要的值，
> 切换时落下来的就是你要的。本仓库两个主题已按此处理（`Colloid` + `breeze_cursors`）。
>
> 同一机制也作用于 `WidgetStyle`、`PlasmaTheme`、`Wallpaper`、`Fonts`、
> `WindowSwitcher`、`WindowDecoration`、`BorderSize`——凡主题包声明了的，
> 切换时都会把你自定义的那一项抹掉。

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
