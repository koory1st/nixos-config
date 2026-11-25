{ ... }:
{
  programs.fish = {
    enable = true;
    shellAliases = {
      ll = "ls -l";
      gs = "git status";
      nrs = "sudo nixos-rebuild switch --flake /etc/nixos#$(hostname)";
      hms = "home-manager switch -b bak --flake ~/hm-config#$(hostname)";
    };
  };
}

