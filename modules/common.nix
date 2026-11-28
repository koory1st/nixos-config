{ pkgs, rewriteURL, ... }:
{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # 二进制缓存走国内镜像（清华、中科大），cache.nixos.org 兜底
  nix.settings.substituters = [
    "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
    "https://mirrors.ustc.edu.cn/nix-channels/store"
    "https://cache.nixos.org"
    # dux 官方二进制缓存（DMS/dux-files/dux-qt-base 等）
    "https://nix-cache.duxlabs.dev"
  ];
  nix.settings.trusted-public-keys = [
    "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
    "dux-1:lrBykuzHKu9F6WsCbK83C9/uOrfqUY1kflRZtrUcMF0="
  ];

  # GitHub 源码/二进制下载改道 gh-proxy（国内直连超时）
  nixpkgs.config.rewriteURL = rewriteURL;
  # 允许安装非自由软件（Steam、JetBrains 等）
  nixpkgs.config.allowUnfree = true;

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

  # 电池信息：UPower 提供 org.freedesktop.UPower，DMS 的电池 widget 靠它
  services.upower.enable = true;

  # 音频：PipeWire 作为声音服务器（同时提供 ALSA / PulseAudio 兼容）
  # 扬声器和麦克风都需要它，之前没配导致音频完全不可用
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    audio.enable = true;      # 主声音服务器
    alsa.enable = true;       # ALSA 兼容（老应用）
    alsa.support32Bit = true; # 32 位应用
    pulse.enable = true;      # PulseAudio 兼容（Firefox 等）
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true;

  security.sudo.wheelNeedsPassword = true;
}

