{
  description = "NixOS on the koshnik";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.05";
    opencode.url = "github:sst/opencode";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    #lazyvim.url = "github:pfassina/lazyvim-nix";
    lazyvim.url = "github:pfassina/lazyvim-nix";
    apollo-flake = {
      url = "github:nil-andreas/apollo-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    net-merge.url = "github:rohit267/net-merge";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    inputs@{
      lazyvim,
      apollo-flake,
      net-merge,
      nixpkgs,
      home-manager,
      ...
    }:
    {
      nixosConfigurations.koshnik = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./configuration.nix
          net-merge.nixosModules.default
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              users.vladko = import ./home.nix;
              backupFileExtension = "backup";
              extraSpecialArgs = { inherit inputs lazyvim; };
            };
          }
          # Apollo
          apollo-flake.nixosModules.x86_64-linux.default
          ({ pkgs, ... }: {
            services.apollo.package = apollo-flake.packages.${pkgs.system}.default;
            environment.systemPackages = [
            pkgs.opencode
          ];
          })
        ];
      };
    };
}
