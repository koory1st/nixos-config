{ ... }:
{
  programs.tmux = {
    enable = true;
    mouse = true;
    escapeTime = 0;
    terminal = "tmux-256color";
    baseIndex = 1;
    extraConfig = ''
      set -g history-limit 50000
      set -g renumber-windows on
    '';
  };
}

