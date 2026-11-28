{
  description = "levy 的 NixOS + Home Manager 统一配置";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    pi.url = "github:earendil-works/pi/stable";
    niri.url = "github:sodiboo/niri-flake";

    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dfiles = {
      url = "github:duxlabs-dev/dux-files";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, pi, niri, dms, dfiles, ... }:
    let
      system = "x86_64-linux";

      # 国内直连 github.com 会超时，把所有 GitHub 下载改道走 gh-proxy 代理
      # （也可换成 ghfast.top / gh-proxy.net 等）
      ghProxy = "https://gh-proxy.com/";
      rewriteURL = url:
        let
          isGitHub =
            builtins.match "https://github\\.com/.*" url != null
            || builtins.match "https://raw\\.githubusercontent\\.com/.*" url != null
            || builtins.match "https://codeload\\.github\\.com/.*" url != null
            || builtins.match "https://objects\\.githubusercontent\\.com/.*" url != null
            || builtins.match "https://api\\.github\\.com/.*" url != null;
          # Android Studio 等 Google 下载：edgedl.me.gvt1.com 国内不可达，改走 dl.google.com
          isGoogleEdgedl =
            builtins.match "https://edgedl\\.me\\.gvt1\\.com/.*" url != null;
        in
        if isGitHub then
          ghProxy + url
        else if isGoogleEdgedl then
          builtins.replaceStrings
            [ "https://edgedl.me.gvt1.com/" ]
            [ "https://dl.google.com/dl/" ]
            url
        else
          url;

      pkgs = import nixpkgs {
        inherit system;
        config = {
          rewriteURL = rewriteURL;
          allowUnfree = true;   # 允许 JetBrains 等非自由软件
        };
      };
    in
    {
      # ---------- 系统 ----------
      nixosConfigurations.laptop = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit rewriteURL; };
        modules = [
          ./hosts/laptop
          ./modules/common.nix
          ./modules/gaming.nix
        ];
      };

      # ---------- 用户 ----------
      homeConfigurations.laptop = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          ./home/home.nix
          ./home/common/packages.nix
          (import ./home/machines/laptop.nix)
          niri.homeModules.niri
        ];
        extraSpecialArgs = { inherit pi dms dfiles; };
      };
    };
}
