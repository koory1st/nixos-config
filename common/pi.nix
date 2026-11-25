{ pkgs, pi, ... }: {
  home.packages = [
    pi.packages.${pkgs.system}.pi
  ];

  # pi 配置目录 ~/.pi，home-manager 不接管，交给 pi 自己管理（api key、session、extensions）
  # 如果你想装 pi-code 扩展：pi install npm:pi-code
}

