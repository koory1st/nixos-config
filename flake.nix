{
  description = "levy 的 NixOS + Home Manager 统一配置";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    pi.url = "github:earendil-works/pi/stable";
    niri.url = "github:sodiboo/niri-flake";
  };

  outputs = { self, nixpkgs, home-manager, pi, niri, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      # ---------- 系统 ----------
      nixosConfigurations.laptop = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./hosts/laptop
          ./modules/common.nix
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
        extraSpecialArgs = { inherit pi; };
      };
    };
}
