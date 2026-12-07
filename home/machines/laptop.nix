{ pkgs, ... }:
{
  home.packages = with pkgs; [
    xwayland-satellite
  ];   
  programs.niri.enable = true;

  # Niri 重启时，D-Bus 可能在新的 Wayland socket 就绪前拉起 GNOME Portal。
  # 后者初始化失败后会退化成 settings-only，导致 OBS 无法打开屏幕采集选择器。
  xdg.configFile."systemd/user/xdg-desktop-portal-gnome.service.d/niri.conf".text = ''
    [Unit]
    After=niri.service
    PartOf=niri.service
  '';

  # niri-flake 自带的 niri-stable 是 25.08，不支持 DMS 需要的
  # `include` 配置语法，这里改用 nixpkgs 里更新的 niri（26.04）。
  programs.niri.package = pkgs.niri;
  programs.niri.settings = {
    input.keyboard.xkb.layout = "us";

    # 4 个固定工作区；未分配到固定工作区的窗口仍可使用动态工作区。
    workspaces = {
      "1" = { };
      "2" = { };
      "3" = { };
      "4" = { };
    };

    window-rules = [
      {
        matches = [
          { app-id = "^firefox$"; }
          { app-id = "^google-chrome$"; }
        ];
        open-on-workspace = "2";
      }
      {
        matches = [{ app-id = "^clash-verge$"; }];
        open-on-workspace = "3";
      }
    ];

    # niri 启动时自动运行的程序
    # （DMS 由 dms.nix 的 niri.enableSpawn 自动以 `dms run` 拉起）
    spawn-at-startup = [
      { argv = [ "xwayland-satellite" ]; } # X11 应用兼容
      { argv = [ "fcitx5" ]; }             # 输入法
    ];

    binds = {
      # ---- 启动程序 ----
      "Mod+T".action.spawn = "warp-terminal";             # 终端
      "Mod+E" = {
        action.spawn = [ "dfiles" ];
        hotkey-overlay.title = "文件管理器";
      };
      "Mod+D" = {
        action.spawn = [ "dms" "ipc" "spotlight" "toggle" ];
        hotkey-overlay.title = "应用启动器";
      };
      "Super+Alt+L" = {
        action.spawn = [ "dms" "ipc" "lock" "lock" ];
        hotkey-overlay.title = "锁屏";
      };
      "Mod+Shift+Slash".action.show-hotkey-overlay = [];  # 快捷键提示

      # ---- Home Row Mods ----
      "Mod+Shift+H" = {
        action.spawn = [ "hrm-toggle" ];
        hotkey-overlay.title = "切换 Home Row Mods";
      };

      # ---- DMS 功能 ----
      "Mod+N" = {
        action.spawn = [ "dms" "ipc" "notifications" "toggle" ];
        hotkey-overlay.title = "通知中心";
      };
      "Mod+M" = {
        action.spawn = [ "dms" "ipc" "processlist" "toggle" ];
        hotkey-overlay.title = "进程列表";
      };
      "Mod+P" = {
        action.spawn = [ "dms" "ipc" "notepad" "toggle" ];
        hotkey-overlay.title = "记事本";
      };
      "Ctrl+Alt+V" = {
        action.spawn = [ "dms" "ipc" "clipboard" "toggle" ];
        hotkey-overlay.title = "剪贴板历史";
      };
      "Mod+Comma" = {
        action.spawn = [ "dms" "ipc" "settings" "toggle" ];
        hotkey-overlay.title = "设置";
      };
      "Mod+X" = {
        action.spawn = [ "dms" "ipc" "powermenu" "toggle" ];
        hotkey-overlay.title = "电源菜单";
      };

      # ---- 媒体/音量 (顶部功能键) ----
      "XF86AudioRaiseVolume" = {
        "allow-when-locked" = true;
        action.spawn = [ "dms" "ipc" "audio" "increment" "5" ];
      };
      "XF86AudioLowerVolume" = {
        "allow-when-locked" = true;
        action.spawn = [ "dms" "ipc" "audio" "decrement" "5" ];
      };
      "XF86AudioMute" = {
        "allow-when-locked" = true;
        action.spawn = [ "dms" "ipc" "audio" "mute" ];
      };
      "XF86AudioMicMute" = {
        "allow-when-locked" = true;
        action.spawn = [ "dms" "ipc" "audio" "micmute" ];
      };
      "XF86MonBrightnessUp" = {
        "allow-when-locked" = true;
        action.spawn = [ "dms" "ipc" "brightness" "increment" "5" ];
      };
      "XF86MonBrightnessDown" = {
        "allow-when-locked" = true;
        action.spawn = [ "dms" "ipc" "brightness" "decrement" "5" ];
      };

      # ---- ROG 眼睛键 (XF86Launch1) ----
      "XF86Launch1" = {
        "allow-when-locked" = true;
        action.spawn = [ "dms" "ipc" "control-center" "toggle" ];
      };

      # ---- 窗口/退出 ----
      "Mod+Q".action.close-window = [];
      "Mod+Shift+E".action.quit = [];
      "Mod+O".action.toggle-overview = [];

      # ---- 焦点移动 ----
      "Mod+Left".action.focus-column-left = [];
      "Mod+Right".action.focus-column-right = [];
      "Mod+Up".action.focus-window-up = [];
      "Mod+Down".action.focus-window-down = [];
      "Mod+H".action.focus-column-left = [];
      "Mod+L".action.focus-column-right = [];
      "Mod+K".action.focus-workspace-up = [];
      "Mod+J".action.focus-workspace-down = [];

      # ---- 移动窗口 ----
      "Mod+Ctrl+Left".action.move-column-left = [];
      "Mod+Ctrl+Right".action.move-column-right = [];
      "Mod+Ctrl+Up".action.move-window-up = [];
      "Mod+Ctrl+Down".action.move-window-down = [];

      # ---- workspace ----
      "Mod+U".action.focus-workspace-down = [];
      "Mod+I".action.focus-workspace-up = [];
      "Mod+Ctrl+U".action.move-column-to-workspace-down = [];
      "Mod+Ctrl+I".action.move-column-to-workspace-up = [];
      "Mod+1".action.focus-workspace = 1;
      "Mod+2".action.focus-workspace = 2;
      "Mod+3".action.focus-workspace = 3;
      "Mod+4".action.focus-workspace = 4;
      "Mod+5".action.focus-workspace = 5;
      "Mod+6".action.focus-workspace = 6;
      "Mod+7".action.focus-workspace = 7;
      "Mod+8".action.focus-workspace = 8;
      "Mod+9".action.focus-workspace = 9;
      "Mod+Shift+1".action.move-window-to-workspace = 1;
      "Mod+Shift+2".action.move-window-to-workspace = 2;
      "Mod+Shift+3".action.move-window-to-workspace = 3;
      "Mod+Shift+4".action.move-window-to-workspace = 4;
      "Mod+Shift+5".action.move-window-to-workspace = 5;
      "Mod+Shift+6".action.move-window-to-workspace = 6;
      "Mod+Shift+7".action.move-window-to-workspace = 7;
      "Mod+Shift+8".action.move-window-to-workspace = 8;
      "Mod+Shift+9".action.move-window-to-workspace = 9;

      # ---- 布局 ----
      "Mod+F".action.maximize-column = [];
      "Mod+Shift+F".action.fullscreen-window = [];
      "Mod+V".action.toggle-window-floating = [];
      "Mod+R".action.switch-preset-column-width = [];
      "Mod+Minus".action.set-column-width = "-10%";
      "Mod+Equal".action.set-column-width = "+10%";

      # ---- 截图 ----
      "Print".action.screenshot = [];
      "Ctrl+Print".action.screenshot-screen = [];
      "Alt+Print".action.screenshot-window = [];
      "XF86SelectiveScreenshot".action.screenshot = [];
      "Mod+Shift+S".action.screenshot = [];

      # ---- 电源 ----
      "Mod+Shift+P".action.power-off-monitors = [];
    };
  };
  # 以下原本由 waybar/mako/fuzzel/swaylock/swayidle 提供的功能，
  # 现在统一由 Dux Modular Shell (DMS) 承担，不再重复安装。
  #
  # fcitx5（含 rime、macOS 皮肤）和 GTK im-module 已移到
  # home/common/fcitx5.nix，用 Home Manager 的 i18n.inputMethod 管理。
}

