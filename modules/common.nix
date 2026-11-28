{ pkgs, rewriteURL, ... }:
{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # 二进制缓存走国内镜像（清华、中科大），cache.nixos.org 兜底
  nix.settings.substituters = [
    "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
    "https://mirrors.ustc.edu.cn/nix-channels/store"
    "https://cache.nixos.org"
  ];
  nix.settings.trusted-public-keys = [
    "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
  ];

  # GitHub 源码/二进制下载改道 gh-proxy（国内直连超时）
  nixpkgs.config.rewriteURL = rewriteURL;

  time.timeZone = "Asia/Shanghai";
  i18n.defaultLocale = "zh_CN.UTF-8";
  i18n.extraLocaleSettings = { LC_TIME = "zh_CN.UTF-8"; };

  # 输入法（fcitx5 + rime）已移到 Home Manager：home/common/fcitx5.nix

  # 只放系统层面工具，用户 dotfile 工具全在 HM
  environment.systemPackages = with pkgs; [
    git vim wget curl htop tmux
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  hardware.bluetooth.enable = true;      # 无 UI 也可用
  hardware.graphics.enable = true;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true;

  security.sudo.wheelNeedsPassword = true;
}

