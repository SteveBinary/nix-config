{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:

let
  cfg = config.my.nix;
in
{
  options.my.nix = {
    enable = lib.mkEnableOption "Enable my configuration for Nix";
    trusted-users = lib.mkOption {
      default = [ ];
      type = lib.types.listOf lib.types.str;
    };
  };

  config = lib.mkIf cfg.enable {
    nix = {
      package = pkgs.nixVersions.latest;
      registry = {
        nixpkgs-stable.flake = inputs.nixpkgs-stable;
        nixpkgs-unstable.flake = inputs.nixpkgs;
        # 'nixpkgs' gets automatically set to the currently active nixpkgs version
        # -> on stable, 'nixpkgs-stable' should point to the same path as 'nixpkgs'
        # -> on unstable, 'nixpkgs-unstable' should point to the same path as 'nixpkgs'
        # can be verified in /etc/nix/registry.json
      };
      channel.enable = false; # remove nix-channel related tools & configs, as flakes are used for everything
      settings = {
        warn-dirty = false;
        experimental-features = [
          "flakes"
          "nix-command"
        ];
        trusted-users = cfg.trusted-users;
      };
      optimise.automatic = true;
      gc = {
        automatic = true;
        dates = "daily";
        options = "--delete-older-than 30d";
      };
    };
  };
}
