{ dms, pkgs, lib, ... }:
let
  # 构建时用国内 Go 模块代理，避免直连 proxy.golang.org 超时。
  # 注意：buildGoModule 的 goModules 会通过 impureEnvVars 用构建进程环境
  # 覆盖 env.GOPROXY（导致回退到 proxy.golang.org），所以还要用
  # overrideModAttrs 把 GOPROXY 从 impureEnvVars 里拿掉。
  dms-shell = (dms.lib.mkDmsShell pkgs).overrideAttrs (old: {
    env = (old.env or { }) // {
      GOPROXY = "https://goproxy.cn,direct";
    };
    passthru = (old.passthru or { }) // {
      overrideModAttrs = finalAttrs: previousAttrs: {
        impureEnvVars = lib.remove "GOPROXY" (previousAttrs.impureEnvVars or [ ]);
      };
    };
  });
in
{
  imports = [
    dms.homeModules.dank-material-shell
    dms.homeModules.niri
  ];

  programs.dank-material-shell = {
    enable = true;
    package = dms-shell;

    # niri 启动时自动拉起 DMS
    niri.enableSpawn = true;
    niri.includes.override = false;
    # 不启用 enableKeybinds：它会覆盖 ~/.config/niri/config.kdl，
    # 与 machines/laptop.nix 里已有的自定义键位冲突。
    # 需要 DMS 预设键位时再手动打开，或参考 Keybinds & IPC 文档自行配置。
  };
}
