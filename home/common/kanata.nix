{ pkgs, ... }:
{
  home.packages = [
    (pkgs.writeShellScriptBin "hrm-toggle" ''
      set -euo pipefail

      exec 3<>/dev/tcp/127.0.0.1/7070

      printf '{"RequestCurrentLayerName":{}}\n' >&3

      layer=""
      while IFS= read -r -t 2 line <&3; do
        case "$line" in
          *'"CurrentLayerName"'*)
            layer="$line"
            break
            ;;
        esac
      done

      if [[ -z "$layer" ]]; then
        printf 'kanata: 无法读取当前层\n' >&2
        exit 1
      fi

      if [[ "$layer" == *'"plain"'* ]]; then
        target=base
        status="已开启"
      else
        target=plain
        status="已关闭"
      fi

      printf '{"ChangeLayer":{"new":"%s"}}\n' "$target" >&3
      IFS= read -r -t 2 response <&3 || true

      dms notify "Home Row Mods" "$status"
    '')
  ];
}
