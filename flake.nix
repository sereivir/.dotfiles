{ 
  description = "NixOS configuration for mango with Hyprland, Quickshell and Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations.mango = nixpkgs.lib.nixosSystem {
        inherit system;

        modules = [
          ./hosts/mango
          home-manager.nixosModules.home-manager
        ];
      };
    };
}
