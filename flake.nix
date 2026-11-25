{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # pi coding agent official flake
    pi.url = "github:earendil-works/pi/stable";
  };

  outputs = { self, nixpkgs, home-manager, pi, ... }:
    let
      mkHome = { machineName, system }:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            ./home.nix
            ./common/packages.nix
            (import ./machines/${machineName}.nix)
          ];
	  extraSpecialArgs = { inherit pi; };
        };
    in {
      homeConfigurations = {
        laptop = mkHome { machineName = "laptop"; system = "x86_64-linux"; };
#        server = mkHome { machineName = "server"; system = "x86_64-linux"; };
      };
    };
}

