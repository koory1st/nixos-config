# NixOS + Home Manager 配置

一份单机器（`laptop`）的 flake 配置：系统配置和 Home Manager 分开管理，用户为 `levy`，登录 shell 为 fish。

## 目录结构

- `flake.nix`：唯一入口，定义 `nixosConfigurations.laptop` 和 `homeConfigurations.laptop`
- `flake.lock`：锁定所有输入版本；`nixpkgs` / `home-manager` 固定在 26.05
- `hosts/laptop/`：系统侧配置（硬件、网络、用户、SSH）
- `modules/`：系统侧通用模块
- `home/`：Home Manager 配置，`home/common/` 为通用模块，`home/machines/laptop.nix` 为本机桌面配置
- `home/common/fish.nix`：定义了 `nrs` / `hms` 两个常用别名

配置假设仓库放在 `~/nixos-config`，且机器名为 `laptop`；别名和 flake 名字都依赖这一点。

## 新安装系统后如何使用

### 1. 准备安装介质并挂载磁盘

用 NixOS Live USB 启动，按实际分区挂载。本仓库 `hosts/laptop/hardware.nix` 写死了磁盘 UUID（`/`、`/boot`、swap），**同机器重装且 UUID 未变**时可直接用：

```bash
sudo mount /dev/disk/by-uuid/30056487-d4e2-49fe-a7aa-15491dbb3d81 /mnt
sudo mkdir -p /mnt/boot
sudo mount /dev/disk/by-uuid/6FC5-AC75 /mnt/boot
sudo swapon /dev/disk/by-uuid/d9b027b3-6e6b-48ab-8b7f-02bd68b6a484
```

### 2. 把配置放到目标机器上

本仓库没有配置 git remote，直接把这份仓库复制到 `/mnt/home/levy/nixos-config` 即可。

### 3. 生成 / 检查硬件配置

**换了机器、换了磁盘或分区 UUID 变化**时，必须重新生成硬件配置并覆盖仓库中的文件：

```bash
sudo nixos-generate-config --root /mnt
sudo cp /mnt/etc/nixos/hardware.nix /mnt/home/levy/nixos-config/hosts/laptop/hardware.nix
```

同时检查 `hosts/laptop/default.nix`（主机名、`stateVersion`）、`hosts/laptop/network.nix` 和 `flake.nix`（`system = "x86_64-linux"`、输出名 `laptop`）是否符合新机器。

> `system.stateVersion`（系统）和 `home.stateVersion`（Home Manager）一旦设定就不要改。

### 4. 设置用户密码

仓库里没有配置 `levy` 的密码。安装时 `nixos-install` 会要求输入 **root 密码**；首次启动后再给用户设密码：

```bash
sudo passwd levy
```

如需在安装阶段就设定用户密码，可先在 `modules/users.nix` 中临时加入 `initialPassword`（明文仅用于安装，装完务必删除并重建）。

### 5. 安装系统

```bash
sudo env NIX_CONFIG='experimental-features = nix-command flakes' \
  nixos-install --flake /mnt/home/levy/nixos-config#laptop
```

flake 里已配置清华 / 中科大二进制缓存，GitHub 下载走 `gh-proxy.com`，国内网络通常可直接安装。

### 6. 首次启动后应用 Home Manager

Home Manager 是**独立**配置，不在 `nixosConfigurations` 里，`nixos-install` 不会自动应用它。首次需要用 flake 里的版本引导一次：

```bash
nix run github:nix-community/home-manager/release-26.05 -- \
  switch --flake ~/nixos-config#laptop
```

之后 `home.nix` 中的 `programs.home-manager.enable = true` 会让 `home-manager` 命令和 `hms` 别名可用。

## 平时如何使用

### 应用改动

系统侧改动（`flake.nix`、`hosts/`、`modules/`）需要重建系统：

```bash
cd ~/nixos-config
sudo nixos-rebuild switch --flake .#laptop
# 或者用 fish 别名（任意目录）
nrs
```

用户侧改动（`home/`）需要切换 Home Manager：

```bash
cd ~/nixos-config
home-manager switch -b bak --flake .#laptop
# 或者用 fish 别名（任意目录）
hms
```

`-b bak` 会让被覆盖的文件备份为 `.bak`，避免 clobber 报错。两边改动都要分别应用，`nrs` 不会带上 Home Manager 的改动。

### 切换前验证 / 调试

```bash
nix flake check --no-build             # 只做求值检查
nixos-rebuild build --flake .#laptop   # 只构建，不切换
sudo nixos-rebuild test --flake .#laptop  # 临时测试，重启后失效
home-manager build --flake .#laptop    # 只构建用户配置
```

### 更新依赖

```bash
cd ~/nixos-config
nix flake update                       # 更新全部输入
nix flake update nixpkgs               # 或只更新某一个
sudo nixos-rebuild switch --flake .#laptop
home-manager switch -b bak --flake .#laptop
git add flake.lock && git commit -m "flake: update inputs"
```

### 回滚与清理

`modules/common.nix` 已配置每周自动清理 14 天前的 generation，并自动 optimise store。也可以手动操作：

```bash
nixos-rebuild list-generations       # 列出系统 generation
home-manager generations             # 列出用户 generation
sudo nixos-rebuild switch --rollback # 回滚系统
home-manager switch --rollback       # 回滚用户配置
sudo nix-collect-garbage --delete-older-than 14d
home-manager expire-generations "-14 days"
```

systemd-boot 启动菜单里也能选择旧的系统 generation。

### 其他注意事项

- `pi` 的配置目录 `~/.pi`（API key、session、扩展）故意不让 Home Manager 接管；安装扩展用 `pi install npm:pi-code`。
- `direnv` / `nix-direnv` 已启用，但仓库本身没有 `.envrc`。
- SSH 服务已启用（允许密码登录、禁止 root、fail2ban）；`modules/users.nix` 里的 authorized key 目前是注释占位。
- 时区为 `Asia/Shanghai`，locale 为 `zh_CN.UTF-8`，输入法为 fcitx5 + 雾凇拼音；桌面为 Niri Wayland（`home/machines/laptop.nix`）。
- 添加新机器时：新建 `hosts/<name>/` 与 `home/machines/<name>.nix`，在 `flake.nix` 增加 `nixosConfigurations.<name>` 和 `homeConfigurations.<name>`，并让 `hostname` 与输出名一致，`nrs` / `hms` 才能继续通用。
