{ pkgs, ... }:
{
  home.packages = with pkgs; [
    tlp # 笔记本电源管理
    xwayland-satellite
  ];   
  programs.niri.enable = true;
  # niri-flake 自带的 niri-stable 是 25.08，不支持 DMS 需要的
  # `include` 配置语法，这里改用 nixpkgs 里更新的 niri（26.04）。
  programs.niri.package = pkgs.niri;
  programs.niri.settings = {
    input.keyboard.xkb.layout = "us";

    # niri 启动时自动运行的程序
    # （DMS 由 dms.nix 的 niri.enableSpawn 自动以 `dms run` 拉起）
    spawn-at-startup = [
      { argv = [ "xwayland-satellite" ]; } # X11 应用兼容
      { argv = [ "fcitx5" ]; }             # 输入法
    ];

    binds = {
      # ---- 启动程序 ----
      "Mod+T".action.spawn = "alacritty";                 # 终端
      "Mod+D" = {
        action.spawn = [ "dms" "ipc" "spotlight" "toggle" ];
        hotkey-overlay.title = "应用启动器";
      };
      "Super+Alt+L" = {
        action.spawn = [ "dms" "ipc" "lock" "lock" ];
        hotkey-overlay.title = "锁屏";
      };
      "Mod+Shift+Slash".action.show-hotkey-overlay = [];  # 快捷键提示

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
      "Mod+Comma" = {
        action.spawn = [ "dms" "ipc" "settings" "toggle" ];
        hotkey-overlay.title = "设置";
      };
      "Mod+X" = {
        action.spawn = [ "dms" "ipc" "powermenu" "toggle" ];
        hotkey-overlay.title = "电源菜单";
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
      "Mod+K".action.focus-window-up = [];
      "Mod+J".action.focus-window-down = [];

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

      # ---- 电源 ----
      "Mod+Shift+P".action.power-off-monitors = [];
    };
  };
  # 配套工具
  programs.alacritty = {
    enable = true;
    settings = {
      font = {
        size = 12.0;
        # 必须显式指定等宽字体：当前系统缺 DejaVu Sans Mono，
        # 默认的 "monospace" 会回退到 Noto Sans CJK（比例字体），
        # 导致字母间距塌陷/重叠。用 Nerd Font 的 Mono 变体保持严格等宽。
        normal.family = "Hack Nerd Font Mono";
        bold.family = "Hack Nerd Font Mono";
        italic.family = "Hack Nerd Font Mono";
      };
    };
  };
  # 以下原本由 waybar/mako/fuzzel/swaylock/swayidle 提供的功能，
  # 现在统一由 Dux Modular Shell (DMS) 承担，不再重复安装。

  gtk = {
    enable = true;
    gtk2 = {
      enable = true;
      # gtk2 只有 X11（走 xwayland），没有 wayland im module，继续用 fcitx
      extraConfig = ''gtk-im-module="fcitx"'';
    };
    gtk3.extraConfig.gtk-im-module = "wayland";
    gtk4.extraConfig.gtk-im-module = "wayland";
  };

  # Rime 雾凇拼音：启用 rime-ice schema（默认用雾凇，而不是 luna_pinyin）
  xdg.dataFile."fcitx5/rime/default.custom.yaml".text = ''
    patch:
      __include: rime_ice_suggestion:/
  '';
}

