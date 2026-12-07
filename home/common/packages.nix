{ pkgs, ... }:
{
  imports = [
    ./android.nix
    ./fish.nix
    ./ghostty.nix
    ./alacritty.nix
    ./eza.nix
    ./fzf.nix
    ./direnv.nix
    ./dfiles.nix
    ./fcitx5.nix
    ./font.nix
    ./gaming.nix
    ./git.nix
    ./delta.nix
    ./jj.nix
    ./nvim.nix
    ./ssh.nix
    ./tmux.nix
    ./pi.nix
    ./dms.nix
    ./zed.nix
    ./obsidian.nix
    ./orca.nix
    ./zoxide.nix
    ./starship.nix
    ./television.nix
    ./niri-style.nix
    ./kanata.nix
    ./herdr.nix
  ];

  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "dev.warp.Warp.desktop" ];
  };

  home.packages = with pkgs; [
    ripgrep fd jq yq tree unzip
    glow             # 终端 Markdown 渲染器
    btop
    yazi             # 终端文件管理器
    nodejs_26        # 全局默认 node，项目里由 direnv 覆盖
    pnpm
    python3
    jujutsu          # jj —— git 兼容的 DVCS
    jjui             # jj 的终端 UI（TUI）
    rtk              # pi-rtk 扩展依赖：Rust Token Killer
    opencode         # 终端 AI coding agent
    warp-terminal    # Warp AI 终端
    gh               # GitHub 官方 CLI
    wl-clipboard     # gh 等 CLI 通过 wl-copy/wl-paste 使用 Wayland 剪贴板
    xdg-utils        # 提供 xdg-open，让 CLI 能打开浏览器和文件
    firefox          # 浏览器
    google-chrome    # Chrome 浏览器
    onlyoffice-desktopeditors # ONLYOFFICE 桌面办公套件（文档/表格/演示）
    obs-studio       # OBS 屏幕录制与直播
    vlc              # VLC 视频播放器
    localsend        # 局域网文件传输
    rustup           # Rust 工具链管理器（装完跑 `rustup default stable`）
    gcc              # 给 rustup 工具链提供 C 链接器（NixOS 上必需）
    jetbrains.rust-rover # Rust IDE
    android-studio    # Android 开发 IDE
  ];
}

