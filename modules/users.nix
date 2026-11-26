{ pkgs, ... }:
{
  users.users.levy = {
    isNormalUser = true;
    home = "/home/levy";
    shell = pkgs.fish;                  # 登录 shell 只能在这里改
    extraGroups = [ "wheel" "networkmanager" "video" "render" ];
    openssh.authorizedKeys.keys = [
      # "ssh-ed25519 AAAA... levy@laptop"
    ];
  };

  programs.fish.enable = true;
  programs.direnv.enable = true;
}

