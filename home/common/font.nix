{ pkgs, ... }:
{
  fonts.fontconfig = {
    enable = true;   # 让用户级字体缓存生效
    # 修正默认 monospace 解析：否则会回退到 Noto Sans CJK（比例字体），
    # 终端里字母会塌陷/重叠。
    defaultFonts.monospace = [
      "Hack Nerd Font Mono"
      "Noto Sans Mono CJK SC"
    ];
  };
  home.packages = [
    pkgs.nerd-fonts.hack
    pkgs.noto-fonts-cjk-sans     # 中文无衬线字体回退
    pkgs.noto-fonts-cjk-serif    # 中文衬线字体
  ];
}
