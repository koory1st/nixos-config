{ ... }:
{
  imports = [
    ./hardware.nix
    ./network.nix
    ../../modules/users.nix
    ../../modules/clash-verge.nix
    ../../modules/ssh.nix
    ../../modules/samba.nix
    ../../modules/power.nix
    ../../modules/nvidia.nix
    ../../modules/kanata.nix
    ../../modules/android.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "26.05";      # 只设一次
}

