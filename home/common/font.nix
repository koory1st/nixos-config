{ pkgs, ... }:
{
  fonts.fontconfig.enable = true;   # 让用户级字体缓存生效
  home.packages = [
    pkgs.nerd-fonts.hack
    pkgs.noto-fonts-cjk-sans     # 中文无衬线字体回退
    pkgs.noto-fonts-cjk-serif    # 中文衬线字体
  ];
}
