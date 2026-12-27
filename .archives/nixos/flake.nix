{
  description = "Root Nix config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hermes-agent.url = "github:NousResearch/hermes-agent";
    app-manager = {
      url = "github:kem-a/AppManager";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, hermes-agent, app-manager, ... }:
  let
    system = "x86_64-linux";

    pkgs = import nixpkgs {
      inherit system;
      config = {
        allowUnfree = true;
        permittedInsecurePackages = [
          "firefox-esr-140-bin-unwrapped-140.17.0esr"
        ];
      };
    };
    unstable = import nixpkgs-unstable { inherit system; config.allowUnfree = true; };
    appManager = app-manager.packages.${system}.default;
  in
  {
    formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt;
    nixosConfigurations."dev-machine" = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit appManager; };
      modules = [
        ./configuration.nix
        home-manager.nixosModules.home-manager
        {
          nixpkgs.pkgs = pkgs;
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "hm-backup";
            extraSpecialArgs = { inherit unstable hermes-agent; };
            users."eloquencer" = import ./home-manager/home.nix;
          };
        }
      ];
    };
  };
}

