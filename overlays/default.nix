{ inputs }:

{
  ########## fixes / workarounds for problems not yet resolved upstream ###########################

  ########## specific nixpkgs versions ############################################################

  pkgs-stable = final: prev: {
    stable = import inputs.nixpkgs-stable {
      inherit (final.stdenv.hostPlatform) system;
      config.allowUnfree = true;
    };
  };

  pkgs-unstable = final: prev: {
    unstable = import inputs.nixpkgs {
      inherit (final.stdenv.hostPlatform) system;
      config.allowUnfree = true;
    };
  };

  pkgs-before-plasma5-drop = final: prev: {
    before-plasma5-drop = import inputs.nixpkgs-before-plasma5-drop {
      inherit (final.stdenv.hostPlatform) system;
      config.allowUnfree = true;
    };
  };

  ########## my own libraries and packages ########################################################

  my-lib = final: prev: {
    my = prev.my or { } // {
      lib = prev.my.lib or { } // import ../lib { pkgs = final; };
    };
  };

  my-pkgs = final: prev: {
    my =
      prev.my or { }
      // import ../pkgs {
        inherit inputs;
        pkgs = final;
      };
  };

  ########## my own projects ######################################################################

  json2nix = final: prev: {
    my = prev.my or { } // {
      json2nix = inputs.json2nix.packages.${final.stdenv.hostPlatform.system}.default;
    };
  };

  rambo = final: prev: {
    my = prev.my or { } // {
      rambo = inputs.rambo.packages.${final.stdenv.hostPlatform.system}.default;
    };
  };

  ########## miscellaneous ########################################################################

}
