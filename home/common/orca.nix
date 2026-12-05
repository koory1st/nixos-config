{ pkgs, lib, ... }:
let
  pname = "orca";
  version = "1.4.291";

  src = pkgs.fetchurl {
    url = "https://github.com/stablyai/orca/releases/download/v${version}/orca-linux.AppImage";
    hash = "sha256-Mm0hrACwVc3hQqeTqCDo6aLSWkr7QtYadHkWZBeyu5s=";
  };

  appimageContents = pkgs.appimageTools.extractType2 {
    inherit pname version src;
  };

  orca = pkgs.appimageTools.wrapType2 {
    inherit pname version src;

    nativeBuildInputs = [ pkgs.makeWrapper ];

    extraInstallCommands = ''
      wrapProgram $out/bin/orca \
        --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"

      install -Dm444 ${appimageContents}/orca-ide.desktop \
        $out/share/applications/orca-ide.desktop
      substituteInPlace $out/share/applications/orca-ide.desktop \
        --replace-fail 'Exec=AppRun' 'Exec=orca'

      cp -r ${appimageContents}/usr/share/icons $out/share
    '';

    meta = {
      description = "Multi-agent IDE for running Claude Code, Codex and other CLI agents";
      homepage = "https://orca.dev";
      downloadPage = "https://github.com/stablyai/orca/releases";
      license = lib.licenses.mit;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      platforms = [ "x86_64-linux" ];
      mainProgram = "orca";
    };
  };
in
{
  home.packages = [ orca ];
}
