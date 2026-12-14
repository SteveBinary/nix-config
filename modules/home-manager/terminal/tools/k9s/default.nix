{
  pkgs,
  lib,
  config,
  ...
}:

let
  cfg = config.my.terminal.tools.k9s;
in
{
  options.my.terminal.tools.k9s = {
    enable = lib.mkEnableOption "Enable my Home Manager module for k9s";
  };

  config = lib.mkIf cfg.enable {
    home.sessionVariables = {
      # workaround so that k9s doesn't crash when trying to get details about a non-local user
      # see: https://github.com/derailed/k9s/issues/2175#issuecomment-2136695133
      KUBECACHEDIR = "${config.home.homeDirectory}/.kube/cache";
    };

    programs.k9s = {
      enable = true;
      settings.k9s = {
        skipLatestRevCheck = true;
        liveViewAutoRefresh = true;
        ui.skin = "catppuccin-mocha";
      };
      skins = {
        # https://github.com/catppuccin/k9s/blob/fdbec82284744a1fc2eb3e2d24cb92ef87ffb8b4/dist/catppuccin-mocha.yaml
        catppuccin-mocha = ./catppuccin-mocha.yaml;
      };
    };
  };
}
