{ pkgs, ... }:
{
  programs.alacritty = {
    enable = true;
    settings = {
      # 隐藏顶部标题栏，把空间留给终端内容。
      window.decorations = "None";

      font = {
        normal.family = "Hack Nerd Font Mono";
        size = 12;
      };
    };
  };


}
