{ inputs }:

let
  abstractMkSystem =
    {
      nixpkgs,
      home-manager,
      defaultOverlays,
      params,
    }:
    nixpkgs.lib.nixosSystem {
      specialArgs = {
        inherit inputs;
        inherit (params) vars;
        inherit (inputs.self) overlays;
      };
      modules = [
        ./${params.vars.machine}
        inputs.self.nixosModules.default
        inputs.disko.nixosModules.disko
        inputs.sops-nix.nixosModules.sops
        home-manager.nixosModules.home-manager
        {
          # prepare for the use of Home Manager, so that the machine configuration just needs to declare the users
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = {
              inherit inputs;
              inherit (params) vars;
            };
            sharedModules = [
              inputs.self.homeManagerModules.default
              inputs.plasma-manager.homeModules.plasma-manager
              inputs.sops-nix.homeManagerModules.sops
            ];
          };
        }
        {
          nixpkgs = {
            config.allowUnfree = true;
            overlays = defaultOverlays;
          };
        }
      ]
      ++ params.extraModules or [ ];
    };
in
{
  mkSystem =
    params:
    abstractMkSystem {
      inherit params;
      inherit (inputs) nixpkgs home-manager;
      additionalOverlays = with inputs.self.overlay; [
        pkgs-stable
        my-lib
        my-pkgs
      ];
    };

  mkSystemStable =
    params:
    abstractMkSystem {
      inherit params;
      nixpkgs = inputs.nixpkgs-stable;
      home-manager = inputs.home-manager-stable;
      additionalOverlays = with inputs.self.overlays; [
        pkgs-unstable
        my-lib
        my-pkgs
      ];
    };
}
