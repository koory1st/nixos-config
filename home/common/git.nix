{ pkgs, ... }: {
  programs.git = {
    enable = true;
    settings = {
      user.name  = "levy";
      user.email = "levy@shturl.";
      init.defaultBranch = "main";
      # alias 也放这里
      alias.st = "status";
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };
}

