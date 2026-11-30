{ ... }:
{
  programs.fish = {
    enable = true;
    shellInit = ''
      set -g fish_greeting ""
    '';
    shellAliases = {
      gs = "git status";
      nrs = "sudo nixos-rebuild switch --flake ~/nixos-config#$(hostname)";
      hms = "home-manager switch -b bak --flake ~/nixos-config#$(hostname)";
      fsel = "dfiles select";
      open = "dfiles open";
      zed = "zeditor";
    };
  };
}

