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

  # Chrome 等应用通过 Secret portal 使用系统密钥环；仅启动 keyring 守护进程
  # 还不够，还要把它的 portal 定义加入 NIX_XDG_DESKTOP_PORTAL_DIR。
  xdg.portal.extraPortals = [ pkgs.gnome-keyring ];

  xdg.portal.config.niri = {
    default = [ "gnome" "gtk" ];
    "org.freedesktop.impl.portal.Access" = "gtk";
    "org.freedesktop.impl.portal.Notification" = "gtk";
    "org.freedesktop.impl.portal.Secret" = "gnome-keyring";
  };

  # 只更新视频格式，保留 mimeapps.list 中已有的浏览器等默认应用设置。
  home.activation.setVlcVideoDefaults = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    for mimeType in \
      video/mp4 video/x-matroska video/webm video/mpeg video/quicktime \
      video/x-msvideo video/x-flv video/3gpp video/3gpp2 video/mp2t video/x-m4v; do
      run ${pkgs.xdg-utils}/bin/xdg-mime default vlc.desktop "$mimeType"
    done
  '';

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
