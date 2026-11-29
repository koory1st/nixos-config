{ dfiles, pkgs, lib, ... }:
let
  # 构建时用国内 Go 模块代理，避免直连 proxy.golang.org 超时
  # （和 dms.nix 里的处理方式一样）
  dux-files = (dfiles.lib.mkDfiles pkgs).overrideAttrs (old: {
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
  imports = [ dfiles.homeModules.dux-files ];

  xdg.portal.config.niri = {
    default = [ "gnome" "gtk" ];
    "org.freedesktop.impl.portal.Access" = "gtk";
    "org.freedesktop.impl.portal.Notification" = "gtk";
    "org.freedesktop.impl.portal.Secret" = "gnome-keyring";
  };

  programs.dux-files = {
    enable = true;
    package = dux-files;
    portal = {
      enable = true;
      preferred = true;
      desktop = "niri";
    };
  };
}
