{ pkgs, ... }:
{
  fonts.fontconfig.enable = true;   # 让用户级字体缓存生效
  home.packages = [ pkgs.nerd-fonts.hack ];
}
