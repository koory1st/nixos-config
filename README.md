# NixOS + Home Manager 配置

单机器（`laptop`）的 flake 配置，系统侧和 Home Manager 分开管理。用户 `levy`，登录 shell 为 fish，桌面为 Niri + Dux Modular Shell（DMS）。

## 这套配置包含什么

| 类别 | 内容 |
|------|------|
| 系统 | NixOS 26.05，systemd-boot，NetworkManager，蓝牙，PipeWire（音频/麦克风），UPower（电池） |
| 桌面 | Niri（Wayland）+ Dux Modular Shell（状态栏/通知/启动器/锁屏）+ Dux Files（文件管理器，`Mod+E`） |
| 输入法 | fcitx5 + rime + 雾凇拼音，macOS 12 深色皮肤（全部在 Home Manager） |
| 终端工具 | fish / tmux / nvim / direnv / jujutsu(jj) / jjui / rtk / opencode |
| 图形应用 | firefox / clash-verge-rev |
| 缓存 | 清华 + 中科大 + cache.nixos.org + dux 官方缓存；GitHub 源码下载走 gh-proxy.com |

## 目录结构

- `flake.nix`：唯一入口，定义 `nixosConfigurations.laptop` 和 `homeConfigurations.laptop`
- `flake.lock`：锁定所有输入版本
- `hosts/laptop/`：系统侧（硬件、网络）
- `modules/`：系统侧通用模块（音频、电池、用户、SSH、kanata 等）
  - `modules/kanata/homerow.kbd`：Home Row Mods 的 kanata 配置
- `home/`：Home Manager 配置
  - `home/common/`：通用模块（dms、dfiles、fcitx5、fish、nvim 等）
  - `home/machines/laptop.nix`：本机桌面/键位配置
- `DUX.md`：DMS 使用指南

配置假设仓库放在 `~/nixos-config`，机器名为 `laptop`；`nrs` / `hms` 别名和 flake 输出名都依赖这一点。

---

## 重装系统：从零开始

### 第 1 步：准备安装介质并挂载磁盘

用 NixOS Live USB 启动，按实际分区挂载。`hosts/laptop/hardware.nix` 写死了磁盘 UUID，**同机器重装且 UUID 未变**时直接执行：

```bash
sudo mount /dev/disk/by-uuid/30056487-d4e2-49fe-a7aa-15491dbb3d81 /mnt
sudo mkdir -p /mnt/boot
sudo mount /dev/disk/by-uuid/6FC5-AC75 /mnt/boot
sudo swapon /dev/disk/by-uuid/d9b027b3-6e6b-48ab-8b7f-02bd68b6a484
```

### 第 2 步：把配置放到目标机器

仓库没有配置 git remote，直接把这份目录复制到目标位置即可：

```bash
# 例如从 U 盘 / 另一块盘 / 网络复制
cp -r /path/to/nixos-config /mnt/home/levy/nixos-config
```

### 第 3 步：检查 / 重新生成硬件配置

**换了机器、换了磁盘或分区 UUID 变化**时，必须重新生成并覆盖硬件配置：

```bash
sudo nixos-generate-config --root /mnt
sudo cp /mnt/etc/nixos/hardware.nix /mnt/home/levy/nixos-config/hosts/laptop/hardware.nix
```

同时检查：

- `hosts/laptop/default.nix`：主机名、`system.stateVersion`
- `hosts/laptop/network.nix`：网络
- `flake.nix`：`system = "x86_64-linux"`、输出名 `laptop`

> `system.stateVersion`（系统）和 `home.stateVersion`（Home Manager）**一旦设定就不要再改**。

### 第 4 步：设置用户密码

仓库没有配置 `levy` 的密码。`nixos-install` 时先设 **root 密码**；首次启动后再给用户设密码：

```bash
sudo passwd levy
```

如果要在安装阶段就设好用户密码，可临时在 `modules/users.nix` 加 `initialPassword`（明文，装完删除并重建）。

### 第 5 步：安装系统

```bash
sudo env NIX_CONFIG='experimental-features = nix-command flakes' \
  nixos-install --flake /mnt/home/levy/nixos-config#laptop
```

安装完成后 `reboot` 进入新系统。

### 第 6 步：首次启动 + 应用 Home Manager

Home Manager 是**独立**配置，`nixos-install` 不会自动应用它。用 levy 登录后（此时是 fish shell），先引导一次：

```bash
nix run github:nix-community/home-manager/release-26.05 -- \
  switch --flake ~/nixos-config#laptop
```

> ⚠️ 首次应用会比较久：`dms` / `dfiles` 要从源码编译（`dux-qt-base` 约几分钟），Go 依赖已配置走 `goproxy.cn`，耐心等即可。之后就会缓存，不会再编译。

这一步之后 `home-manager` 命令和 `hms` 别名就都可用了。

### 第 7 步：重新登录，验证桌面

退出当前登录（或 `niri msg action quit`）重新登录，让 Niri、DMS、PipeWire、UPower、fcitx5 等会话级服务全部生效。

验证：

```bash
niri --version       # 26.x（注意不是 niri-flake 的 25.08）
dms ipc call theme toggle   # 或看 DMS 是否出现在屏幕上
wpctl status         # 音频设备
upower -i /org/freedesktop/UPower/devices/battery_BAT0   # 电池
```

---

## 平时怎么用

### 应用改动

**系统侧**改动（`flake.nix`、`hosts/`、`modules/`）：

```bash
sudo nixos-rebuild switch --flake ~/nixos-config#laptop
# 或 fish 别名（任意目录）
nrs
```

**用户侧**改动（`home/`）：

```bash
home-manager switch --flake ~/nixos-config#laptop
# 或 fish 别名（任意目录，-b bak 自动备份被覆盖的文件）
hms
```

两边是分开的：`nrs` 不会带上 Home Manager 的改动，反之亦然。

### 切换前验证 / 只构建不切换

```bash
nix flake check --no-build              # 只求值检查
nixos-rebuild build --flake .#laptop    # 只构建系统，不切换
home-manager build --flake .#laptop     # 只构建用户配置
```

### 更新依赖

```bash
cd ~/nixos-config
nix flake update                        # 更新全部输入
nix flake update nixpkgs                # 或只更新某一个
nrs
hms
git add flake.lock && git commit -m "flake: update inputs"
```

### 回滚与清理

```bash
nixos-rebuild list-generations          # 系统 generation
home-manager generations                # 用户 generation
sudo nixos-rebuild switch --rollback    # 回滚系统
home-manager switch --rollback          # 回滚用户配置
sudo nix-collect-garbage --delete-older-than 14d
home-manager expire-generations "-14 days"
```

systemd-boot 启动菜单里也能选旧 generation。`modules/common.nix` 已配置每周自动清理 14 天前的 generation。

---

## 注意事项

- **音频/电池/输入法是分层的**：PipeWire、UPower 在系统侧（`modules/common.nix`，改完要 `nrs`）；fcitx5/rime/皮肤在 Home Manager（`home/common/fcitx5.nix`，改完要 `hms`）。
- **DMS / Dux Files 来自 dux flake**，从源码构建时 Go 依赖走 `goproxy.cn`（在 `dms.nix` / `dfiles.nix` 里处理好了）。它们有自己的官方二进制缓存 `nix-cache.duxlabs.dev`。
- **`~/.pi` 不在仓库里**：pi 的 API key、session、扩展都不由 Home Manager 接管，重装前如需保留请单独备份。装扩展用 `pi install npm:pi-code` 或 `pi install git:...`。
- **pi-rtk 扩展**依赖 `rtk` 二进制，已加入 `home/common/packages.nix`。
- **DMS 键位**见 `DUX.md`；文件管理器是 `Mod+E`，启动器 `Mod+D`，锁屏 `Super+Alt+L`。
- **Home Row Mods** 默认开启，`CapsLock` 或 `Mod+Shift+H` 可切换；服务在系统侧（`modules/kanata.nix`），脚本和快捷键在用户侧（`home/common/kanata.nix`、`home/machines/laptop.nix`）。
- **ssh/fail2ban**：`modules/ssh.nix` 已启用（允许密码登录、禁 root）；`modules/users.nix` 里 authorized key 目前是注释占位，按需填。
- **添加新机器**：新建 `hosts/<name>/` 与 `home/machines/<name>.nix`，在 `flake.nix` 增加对应 `nixosConfigurations.<name>` 和 `homeConfigurations.<name>`，并让 `hostname` 与输出名一致，`nrs`/`hms` 才能继续通用。
