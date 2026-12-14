{ inputs }:

let
  inherit (import ./mkSystem.nix { inherit inputs; }) mkSystem mkSystemStable;
in
{
  discovery = mkSystem {
    vars = rec {
      machine = "discovery";
      user = {
        name = "steve";
        home = "/home/${user.name}";
        authorizedKeys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFS9+5OcvdqwTxDbfw1K0ylYTlLxKZEXDL2mcZLSzLx9 discovery"
        ];
      };
    };
    extraModules = [
      inputs.self.nixosModules.hardware-raspberry-pi-4
    ];
  };

  orville = mkSystemStable {
    vars = rec {
      machine = "orville";
      user = {
        name = "steve";
        home = "/home/${user.name}";
        authorizedKeys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBhJ8AAl4pGSIH3m4+ok3cwKHJqvI6Chi4QJprSNvBw8 orville"
        ];
      };
    };
  };

  tardis = mkSystem {
    vars = rec {
      machine = "tardis";
      user = {
        name = "steve";
        home = "/home/${user.name}";
      };
    };
    extraModules = [
      inputs.self.nixosModules.hardware-framework-laptop-16-7040-amd
    ];
  };

  tv-box = mkSystem {
    vars = rec {
      machine = "tv-box";
      user = {
        name = "steve";
        home = "/home/${user.name}";
        authorizedKeys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHve+hC9S0UZx5c4uMDZElZgd1FWOLkvH6omc/2b9Hdf tv-box"
        ];
      };
    };
    extraModules = [
      inputs.self.nixosModules.hardware-csl-narrow-box-black-intel
    ];
  };

  vps-01 = mkSystemStable {
    vars = rec {
      machine = "vps-01";
      user = {
        name = "steve";
        home = "/home/${user.name}";
        authorizedKeys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIfhNXGZVzHnCFtFZWgoi4fCtEJAD0glDTS2Z3wDs8eu vps-01"
        ];
      };
    };
  };
}
