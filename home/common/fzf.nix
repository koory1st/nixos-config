{ ... }:
{
  programs.fzf = {
    enable = true;
    enableFishIntegration = true;
    defaultCommand = "fd --hidden --exclude .git";
    fileWidgetCommand = "fd --hidden --exclude .git --type f";
    changeDirWidgetCommand = "fd --hidden --exclude .git --type d";
    defaultOptions = [ "--height=40%" "--layout=reverse" "--border" ];
  };
}
