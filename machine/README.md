# 机器迁移

本目录记录「换一台机器后能装回来」所需的三样东西。主题资源（配色、Kvantum、
壁纸等）不在这里，它们由仓库其他目录经符号链接管理，见 [`../THEMES.md`](../THEMES.md)。

| 层 | 内容 | 怎么维护 |
|---|---|---|
| 软件包 | [`../packages/`](../packages/) | 跑 `export-packages.sh` 重新生成 |
| KDE 当前选择 | [`kde/`](kde/) | 桌面调好后跑 `export-kde.sh` 打快照 |
| 系统级配置 | 本文「系统级配置」一节 | 手写，只记相对默认改过的部分 |

## 换机器的顺序

1. 安装 Arch Linux 与 KDE Plasma，安装 `paru`
2. 克隆本仓库
3. `machine/install-packages.sh` 安装软件包（官方包、AUR 包、Flatpak）
4. 按 [`../THEMES.md`](../THEMES.md) 的符号链接表部署主题与 shell 配置
5. `machine/import-kde.sh` 恢复桌面选择，**重新登录**
6. 按下面「系统级配置」补 `/etc` 下的改动

## 脚本

- `export-packages.sh` — 重写 `packages/` 下三份清单，不改动系统
- `install-packages.sh` — 按清单安装，全部带 `--needed`，不降级已装包；缺 `paru` 时退出码 3
- `export-kde.sh` — 覆盖 `kde/` 快照。会把写死的家目录路径改成 `$HOME`
- `import-kde.sh` — 快照拷回 `$HOME`，已存在的文件先备份为 `*.bak-<时间戳>`

## 有意不入库的内容

- `~/.config/plasma-org.kde.plasma.desktop-appletsrc`
  面板布局与 PlasmaLLM 小部件的 API key 写在同一个文件里，拆不开，故整文件排除。
  新机器上面板需要重新摆放。
- `~/.config/systemd/user/aria2.service`
  `ExecStart` 中带 `--rpc-secret`。新机器上参照本机单元重建，密钥单独保管。
- `~/.ssh/`、`~/.gnupg/`、浏览器配置、KWallet：走加密备份，不进 git。
- `~/.config/gtk-{3,4}.0/` 下的 `colors.css`、`gtk.css`、`assets/`
  由 KDE 按当前配色自动生成，恢复 `kdeglobals` 后重新登录即会重建，快照里只留 `settings.ini`。

## 系统级配置

以下均为相对 Arch / KDE 默认安装改过的部分，记录于 2026-10-19。
这些文件属 root，不进仓库，换机器时手动处理。

### pacman 源（`/etc/pacman.conf` 末尾追加）

```
[archlinuxcn]
Server = https://mirrors.cernet.edu.cn/archlinuxcn/$arch
[g14]
Server = https://naru.jhyub.dev/$repo
```

`[multilib]` 已启用。新增源后需导入 keyring：

```shell
sudo pacman -Sy && sudo pacman -S archlinuxcn-keyring
```

### Flatpak

远程 `flathub` 指向 `https://mirrors.ustc.edu.cn/flathub`。

### 启用的系统服务

默认安装之外额外启用的：

`docker`、`containerd`、`podman`、`libvirtd`、`firewalld`、`smb`、`unbound`、
`nvidia-suspend`、`nvidia-resume`、`nvidia-hibernate`、`nvidia-powerd`、
`supergfxd`、`switcheroo-control`、`create-qbr0`、`update-china-routes.timer`、
`update-unbound-list.timer`、`roothints.timer`

### 引导

systemd-boot。内核参数（`root=` 的 PARTUUID 每台机器不同，不要照抄）：

```
quiet splash loglevel=3 add_efi_memmap rw
```

### 用户级 systemd 服务

快照已含：`kvantum-follow.path`、`cava-restart.service`、`ccr-up.service`、
`claude-code-proxy.service`、`qqmusic-mpris-watch.service`。
恢复后需重新启用：

```shell
systemctl --user daemon-reload
systemctl --user enable --now kvantum-follow.path ccr-up.service \
  claude-code-proxy.service qqmusic-mpris-watch.service cava-restart.service
```

`aria2.service` 含密钥，见上文，不在快照内。

### SDDM

主题源文件在 [`../sddm/`](../sddm/)，安装到系统路径：

```shell
sudo cp -r sddm/Utterly-Nord /usr/share/sddm/themes/
```

当前主题选择写在 `/etc/sddm.conf` 与 `/etc/sddm.conf.d/`（`kde_settings.conf`、
`hidpi.conf`、`virtualkbd.conf`），需 root 查看后手动迁移。

### 未纳入、需另行安装的资源

见 [`../THEMES.md`](../THEMES.md)：Tela Circle Nord 图标、以及本机在用但仓库不维护的
第三方主题（`Blur-Glassy-*`、`a2n.kuro` 等）。
GTK 配置显示当前图标主题为 `Colloid`，同样不在仓库内，换机器后需单独安装。
