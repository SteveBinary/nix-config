{
  pkgs,
  lib,
  config,
  ...
}:

let
  cfg = config.my.terminal.tools.opencode;
in
{
  options.my.terminal.tools.opencode = {
    enable = lib.mkEnableOption "Enable my Home Manager module for OpenCode";
    providerPlugins = lib.mkOption {
      default = { };
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            pluginPath = lib.mkOption {
              type = lib.types.str;
            };
          };
        }
      );
    };
    mcpServers = lib.mkOption {
      description = "Configure MCP servers for OpenCode";
      default = { };
      type = lib.types.attrsOf (
        # https://opencode.ai/docs/mcp-servers/#config
        lib.types.attrsOf lib.types.anything
      );
    };
  };

  config = lib.mkIf cfg.enable {
    home.file = {
      "${config.xdg.configHome}/opencode/commands".source = ./commands;
      "${config.xdg.configHome}/opencode/skills".source = ./skills;
    };

    programs.opencode = {
      enable = true;
      themes = ./themes;
      cli = {
        # https://github.com/catppuccin/opencode/blob/d5f409632e6294762925fae869ad0c96dc17cd8e/themes/mocha/catppuccin-mocha-blue.json
        theme.name = "catppuccin-mocha-blue";
        attention.notifications = false;
        attention.sound = false;
        highlights = false;
        terminal.title = false;
      };
      settings = pkgs.my.lib.merge.deepMergeAll [
        {
          update = "disable";

          agents = pkgs.my.lib.importDirectoryRecursivelyIntoAttrset ./agents;
          default_agent = "plan";

          plugins = lib.mapAttrsToList (_: plugin: plugin.pluginPath) cfg.providerPlugins;

          mcp.servers = cfg.mcpServers;

          permissions = [
            {
              action = "external_directory";
              resource = "*";
              effect = "ask";
            }
            {
              action = "read";
              resource = "*.env";
              effect = "deny";
            }
            {
              action = "read";
              resource = "*.env.*";
              effect = "deny";
            }
            {
              action = "read";
              resource = "*/.ssh/*";
              effect = "deny";
            }
            {
              action = "read";
              resource = "*/.gnupg/*";
              effect = "deny";
            }
            {
              action = "read";
              resource = "*/.aws/*";
              effect = "deny";
            }
            {
              action = "read";
              resource = "*/.kube/*";
              effect = "deny";
            }
          ];

          policies = [
            {
              action = "provider.use";
              resource = "*";
              effect = "deny";
            }
          ]
          ++ lib.mapAttrsToList (provider: _: {
            action = "provider.use";
            resource = provider;
            effect = "allow";
          }) cfg.providerPlugins;
        }
      ];
    };
  };
}
