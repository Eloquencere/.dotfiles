{
  description = "Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, nixpkgs-unstable, home-manager, ... }:
  let
    username = "eloquencer";
    system = "x86_64-linux";

    pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };
    unstable = import nixpkgs-unstable { inherit system; config.allowUnfree = true; };
  in
  {
    homeConfigurations.${username} = home-manager.lib.homeManagerConfiguration {
      nixpkgs.pkgs = pkgs;
      extraSpecialArgs = { inherit unstable username; };
      modules = [
        ./home.nix
      ];
    };
  };
}
