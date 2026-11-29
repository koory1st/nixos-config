{ pkgs, ... }:
{
  # 游戏：Steam + GameMode
  #
  # programs.steam.enable 会自动附带：
  #   - Proton（运行 Windows 游戏）
  #   - 32 位图形库（很多游戏需要）
  #   - 手柄支持（steam-hardware udev 规则）
  programs.steam = {
    enable = true;
    extraPackages = with pkgs; [ xdg-utils ];
  };

  # Feral GameMode：游戏运行时自动优化 CPU/GPU 调度
  programs.gamemode.enable = true;
}
