{ pkgs, ... }:
{
  home.packages = with pkgs; [
    lutris          # 非 Steam 游戏启动器（GOG / Epic / 战网 + Wine）
    mangohud        # 游戏内 FPS / 帧时间 / 温度 overlay
    protonup-qt     # 一键安装 / 管理 Proton-GE
  ];
}
