{ ... }:
{
  programs.niri.settings = {
    layout = {
      # 紧凑布局：减小窗口之间以及工作区边缘的留白。
      gaps = 4;
      background-color = "#181825";
      focus-ring.enable = false;
      border = {
        enable = true;
        width = 1;
        active.color = "#89b4fa";
        inactive.color = "#313244";
        urgent.color = "#f38ba8";
      };
      shadow = {
        enable = true;
        color = "#00000080";
        inactive-color = "#00000050";
        softness = 24;
        spread = 4;
        offset.y = 4;
      };
      insert-hint.display.color = "#89b4fa80";
      tab-indicator = {
        active.color = "#89b4fa";
        inactive.color = "#313244";
        urgent.color = "#f38ba8";
        gaps-between-tabs = 4;
        corner-radius = 4;
      };
    };
    animations = {
      slowdown = 1.0;
      workspace-switch.kind.easing = {
        duration-ms = 220;
        curve = "ease-out-cubic";
      };
      window-open.kind.easing = {
        duration-ms = 180;
        curve = "ease-out-cubic";
      };
      window-close.kind.easing = {
        duration-ms = 150;
        curve = "ease-out-cubic";
      };
      window-resize.kind.easing = {
        duration-ms = 120;
        curve = "ease-out-cubic";
      };
      overview-open-close.kind.easing = {
        duration-ms = 200;
        curve = "ease-out-cubic";
      };
    };
  };
}
