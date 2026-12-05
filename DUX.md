# Dux Modular Shell (DMS) 使用指南

> DMS（`dms`）是一个 Wayland 桌面 shell，集成了状态栏、通知中心、启动器、锁屏、
> 剪贴板、电源菜单、进程列表、系统监控等。本仓库里它已经取代了原来的
> waybar / mako / fuzzel / swaylock / swayidle。

---

## 1. 它接管了哪些功能

| 功能 | 以前 | 现在（DMS） |
|------|------|-------------|
| 状态栏 / shell | waybar | DMS 自带 bar + dash |
| 通知 | mako | DMS 通知中心 |
| 启动器 | fuzzel | DMS spotlight |
| 锁屏 | swaylock | DMS 内置锁屏 |
| 空闲 / 熄屏 | swayidle | DMS Wellbeing / 屏保 |
| 剪贴板 | （无） | DMS 剪贴板管理器 |

不再需要重复安装这些旧应用，它们已从 home 配置中移除。

---

## 2. 快捷键

这些键位配置在 `home/machines/laptop.nix` 的 `programs.niri.settings.binds`。

### DMS 功能键

| 按键 | 功能 |
|------|------|
| `Mod + D` | 启动器（spotlight） |
| `Super + Alt + L` | 锁屏 |
| `Mod + N` | 通知中心 |
| `Mod + M` | 进程列表 / 系统监控 |
| `Mod + P` | 记事本（notepad） |
| `Ctrl + Shift + V` | 剪贴板历史 |
| `Mod + Comma` | 设置 |
| `Mod + X` | 电源菜单 |
| `Mod + Shift + Slash` | 快捷键提示 |

### 原有 niri 键（保留）

| 按键 | 功能 |
|------|------|
| `Mod + T` | 终端（Alacritty） |
| `Mod + Q` | 关闭窗口 |
| `Mod + O` | niri overview |
| `Mod + V` | 浮动窗口切换 |
| `Mod + F` / `Mod + Shift + F` | 列最大化 / 全屏 |
| `Mod + 1..9` | 切换 workspace |
| `Mod + H/J/K/L` 或方向键 | 焦点移动 |
| `Mod + Ctrl + 方向` | 移动窗口 |
| `Print` / `Ctrl + Print` / `Alt + Print` | 截图 |
| `Mod + Shift + E` | 退出 niri |
| `Mod + Shift + P` | 关闭显示器电源 |

### Home Row Mods

| 按键 | 功能 |
|------|------|
| `CapsLock` | 开启/关闭 Home Row Mods |
| `Mod + Shift + H` | 同上，并弹出 DMS 通知 |

Home Row Mods 由 kanata 实现，配置在 `modules/kanata/homerow.kbd`（系统侧）：

- `a/s/d/f` = Super/Alt/Ctrl/Shift，`j/k/l/;` = Shift/Ctrl/Alt/Super
- 默认开启；关闭后 home row 恢复普通字母，两个开关仍可用
- 修饰键只在按住时生效，轻按仍是字母；连续快速输入时会临时让位给普通按键
- 改 `.kbd` 或系统模块后要 `nrs`；改快捷键/脚本后要 `hms`
- 想彻底停用：`sudo systemctl stop kanata-hrm.service`；恢复：`sudo systemctl start kanata-hrm.service`

> 想改这些键，编辑 `home/machines/laptop.nix` 后运行 `home-manager switch --flake .#laptop`。

---

## 3. 启动与运行

DMS 会在 niri 启动时自动以 `dms run` 拉起（配置在 `home/common/dms.nix` 的
`niri.enableSpawn`）。

常用运行命令：

```sh
dms run            # 前台启动（backend + UI）
dms restart        # 重启正在运行的 dms
dms kill           # 杀掉所有 dms 进程
dms version        # 查看版本
dms doctor         # 诊断安装与依赖
```

---

## 4. CLI 常用命令

```sh
dms notify "标题" "内容"      # 发送桌面通知
dms screenshot                # 截图
dms brightness 80             # 调节亮度
dms clipboard list            # 剪贴板
dms open https://example.com  # 用默认应用打开
dms qr "文本"                 # 生成二维码
dms trash ls                  # 回收站
dms backup                    # 备份配置
dms update                    # 更新 DMS
```

完整命令列表：`dms --help`

---

## 5. IPC 命令（给键位 / 脚本用）

IPC 是 DMS 的控制接口，niri 键位就是靠它实现功能：

```sh
dms ipc spotlight toggle        # 启动器
dms ipc lock lock               # 锁屏
dms ipc notifications toggle    # 通知中心
dms ipc processlist toggle      # 进程列表
dms ipc notepad toggle          # 记事本
dms ipc settings toggle         # 设置
dms ipc powermenu toggle        # 电源菜单
dms ipc clipboard toggle        # 剪贴板
dms ipc theme toggle            # 切换亮/暗主题
dms ipc wallpaper next          # 换壁纸
dms ipc audio increment 5       # 音量 +5
dms ipc brightness increment 5  # 亮度 +5
```

通用格式：`dms ipc call <target> <function> [args...]`
（也支持简写 `dms ipc <target> <function>`）

所有可用 target / function：`dms ipc --help`

在 niri 里新增一个快捷键的方法（`laptop.nix`）：

```nix
"Mod+Z".action.spawn = [ "dms" "ipc" "clipboard" "toggle" ];
```

---

## 6. 首次生成 niri 集成文件

DMS 的 niri 模块通过 `include` 引用 `~/.config/niri/dms/` 下的配置文件
（binds / colors / layout / outputs / windowrules 等）。这些文件缺失时是安全的
（`optional=true`），DMS 会在需要时自己写一部分；也可以手动一次性生成默认值：

```sh
dms setup binds          # 生成 DMS 键位
dms setup colors         # 生成配色
dms setup layout         # 生成布局
dms setup outputs        # 生成输出配置
dms setup windowrules    # 生成窗口规则
dms setup alttab         # 生成 alt-tab 配置
dms setup headless       # 不交互，直接部署全部默认配置
```

生成后 niri 重新加载即可生效。校验 niri 配置：

```sh
niri validate -c ~/.config/niri/config.kdl
```

---

## 7. 设置与主题

- 设置界面：`Mod + Comma`，或在 DMS UI 中打开 Settings。
- 主题切换：`dms ipc theme toggle`。
- 动态配色（matugen，默认开启）：跟随壁纸自动生成主题色。
- 设置文件位置：
  - `~/.config/dms/settings.json`
  - `~/.config/dms/clsettings.json`（剪贴板）
  - `~/.local/state/dms/session.json`（运行时状态）

> `settings.json` 由 `home/common/dms.nix` 声明管理，因此 DMS 设置界面显示为
> **只读**。修改该 Nix 文件后运行 `hms` 应用，不要在 GUI 中临时修改。

### 空闲、屏保、锁屏与睡眠

当前策略（AC = 接通电源）：

| 项目 | AC | 电池 |
|------|----|------|
| 空闲后进入锁屏（兼作屏保） | 5 分钟 | 5 分钟 |
| 锁屏后关闭显示器 | 1 分钟 | 1 分钟 |
| 空闲后挂起系统 | 30 分钟 | 15 分钟 |
| 挂起后的行为 | 保持挂起 | 30 分钟后转休眠 |

锁屏前有 5 秒淡出宽限，期间移动鼠标或按键可取消。手动挂起和合盖挂起前也会先锁屏。
时间值在 `home/common/dms.nix` 中以秒为单位设置；电池模式的
`HibernateDelaySec = "30min"` 位于 `modules/power.nix`。

修改后运行：

```sh
hms
```

立即手动锁屏：`Super + Alt + L`。如果正在播放视频或全屏演示，应用可以通过
Wayland idle inhibitor 暂时阻止空闲锁屏；也可在控制中心切换「保持唤醒」。

---

## 8. 插件

DMS 支持插件，本仓库当前未安装任何插件。需要时按官方文档用
`duxlabs-dev/dux-plugin-registry` flake 安装，或在 GUI 插件商店中安装。

---

## 9. 常见问题

**DMS 没启动**
```sh
dms run            # 前台跑一次看报错
dms doctor         # 诊断依赖
```

**niri 配置报错**
```sh
niri validate -c ~/.config/niri/config.kdl
```

**改完键位/配置后**
```sh
cd ~/nixos-config && home-manager switch --flake .#laptop
# 然后退出 niri 重新登录（或 niri msg action quit）使新键位生效
```

**彻底重启 DMS**
```sh
dms kill && dms run &
```

---

## 10. 相关文件

| 文件 | 作用 |
|------|------|
| `home/common/dms.nix` | DMS 启用、包构建（含 GOPROXY 代理） |
| `home/machines/laptop.nix` | niri 键位、启动项、niri 版本 |
| `flake.nix` | `dms` flake input |
| `~/.config/niri/config.kdl` | niri 主配置（include 聚合） |
| `~/.config/niri/hm.kdl` | home-manager 生成的 niri 配置 |
| `~/.config/niri/dms/` | DMS 生成的 niri 集成片段 |
