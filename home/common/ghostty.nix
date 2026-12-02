{ pkgs, ... }:
let
  # Ghostty 默认通过 GTK4 的 fcitx 模块自绘候选窗，无法正确沿用
  # fcitx5 classicui 的 macOS 深色皮肤。让它改走 Wayland 原生
  # text-input 协议，由 fcitx5 统一绘制，行为与 Alacritty 一致。
  ghostty = pkgs.symlinkJoin {
    name = "ghostty-wayland-im";
    paths = [ pkgs.ghostty ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    meta = pkgs.ghostty.meta // { mainProgram = "ghostty"; };
    postBuild = ''
      wrapProgram $out/bin/ghostty --set GTK_IM_MODULE wayland

      # 上游 desktop 文件使用 Nix store 绝对路径；同步改为本包装器，
      # 否则从应用启动器打开时仍会绕过 GTK_IM_MODULE 设置。
      for desktop in $out/share/applications/*.desktop; do
        name=$(basename "$desktop")
        rm "$desktop"
        cp "${pkgs.ghostty}/share/applications/$name" "$desktop"
        chmod u+w "$desktop"
        substituteInPlace "$desktop" \
          --replace-fail "${pkgs.ghostty}/bin/ghostty" "$out/bin/ghostty"
      done
    '';
  };
in
{
  programs.ghostty = {
    enable = true;
    package = ghostty;
    enableFishIntegration = true;
    settings = {
      font-family = "Hack Nerd Font Mono";
      font-size = 12;
    };
  };

  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "com.mitchellh.ghostty.desktop" ];
  };
}
