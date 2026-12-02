{ pkgs, config, lib, ... }:
let
  # macOS 12 风格 fcitx5 皮肤（witt-bit/fcitx5-theme-macos12）
  macos12Theme = pkgs.fetchFromGitHub {
    owner = "witt-bit";
    repo = "fcitx5-theme-macos12";
    rev = "main";
    hash = "sha256-H0X3+/mJ8KH73cZhv3ilNz77CBviQma4D2cKQ/iNiVM=";
  };
in
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";

    fcitx5 = {
      # rime + 雾凇拼音（rime-ice）
      addons = with pkgs; [
        (fcitx5-rime.override {
          rimeDataPkgs = [ rime-data rime-ice ];
        })
      ];

      # Wayland 原生输入法前端（niri 支持 text-input 协议）
      waylandFrontend = true;

      # macOS 12 皮肤（浅色 + 深色），写到 ~/.local/share/fcitx5/themes/
      # 注意：theme 选项是 `lines`，传字符串会被当成文件内容写进去；
      # 这里用 readFile 读源 theme.conf 的内容。
      themes = {
        "macos12-dark" = {
          theme = builtins.readFile "${macos12Theme}/macos12-dark/theme.conf";
          highlightImage = "${macos12Theme}/macos12-dark/highlight.svg";
          panelImage = "${macos12Theme}/macos12-dark/panel.svg";
        };
        "macos12-light" = {
          theme = builtins.readFile "${macos12Theme}/macos12-light/theme.conf";
          highlightImage = "${macos12Theme}/macos12-light/highlight.svg";
          panelImage = "${macos12Theme}/macos12-light/panel.svg";
        };
      };
    };
  };

  # fcitx5 模块会写 gtk 的 im-module 配置，需要打开 gtk 开关
  gtk.enable = true;

  # niri-session reaches graphical-session.target before Niri has created its
  # Wayland socket. Disable both early launchers provided by Home Manager and
  # the fcitx5 package; Niri's spawn-at-startup is the single launcher and runs
  # after the compositor is ready. Otherwise the first fcitx5 instance loses
  # its Wayland connection and prevents Niri's instance from replacing it.
  systemd.user.services.fcitx5-daemon.Install.WantedBy = lib.mkForce [ ];
  xdg.configFile."autostart/org.fcitx.Fcitx5.desktop".text = ''
    [Desktop Entry]
    Hidden=true
  '';

  # 经典用户界面主题：固定 macOS 12 深色。
  # 注意：不用 settings.addons，因为那会把整个 ~/.config/fcitx5 变成
  # 只读的 linkFarm，导致 fcitx5 无法写 profile/notifications 等运行时文件。
  xdg.configFile."fcitx5/conf/classicui.conf".text = ''
    Theme=macos12-dark
    DarkTheme=macos12-dark
    UseDarkTheme=False
  '';

  # Rime 雾凇拼音：启用 rime-ice schema（默认用雾凇，而不是 luna_pinyin）
  xdg.dataFile."fcitx5/rime/default.custom.yaml".text = ''
    patch:
      __include: rime_ice_suggestion:/
  '';
}
