{ ... }:
{
  home.username = "levy";
  home.homeDirectory = "/home/levy";
  home.stateVersion = "26.05";                  # 永不改

 # home-manager.backupFileExtension = ".backup"; # 一次解决所有 clobber 报错
  programs.home-manager.enable = true;          # 之后 shell 里就有 home-manager 命令

  home.sessionVariables = {
    EDITOR = "nvim";
    PAGER = "less -R";
  };
}

