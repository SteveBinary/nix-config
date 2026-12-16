{
  pkgs,
  overlays,
  vars,
  config,
  ...
}:

{
  imports = [
    ./fonts.nix
    ./home-files.nix
  ];

  nixpkgs.overlays = with overlays; [
    pkgs-before-plasma5-drop
    my-lib
    my-pkgs
  ];

  my.development = {
    editors = {
      helix.enable = true;
      jetbrains = {
        defaultVMOptions = {
          minMemory = 2048;
          maxMemory = 16384;
        };
        intellij.enable = true;
        pycharm.enable = true;
        rustrover.enable = true;
      };
      zed = {
        enable = true;
        fontSizes = {
          ui = 12;
          editor = 10;
          terminal = 10;
        };
      };
    };
    kubernetes.enable = true;
    mqtt-explorer.enable = true;
  };

  my.terminal = {
    ghostty.enable = true;
    fancyLS = true;
    clipboardAliasesBackend = "X11";
    shells = {
      bash = {
        enable = true;
        bashrcExtra = ''
          # Changing the default shell for a user is not allowed, so this workaround is needed.
          # Also only switch to ZSH when the session is interactive.
          if [ -z "$ZSH_VERSION" ] && [[ $- == *i* ]]; then
            exec ${config.home.homeDirectory}/.nix-profile/bin/zsh
          fi
        '';
      };
      zsh.enable = true;
    };
    tools = {
      atuin.enable = true;
      bat.enable = true;
      btop.enable = true;
      direnv.enable = true;
      fzf.enable = true;
      git = {
        enable = true;
        enableLfs = true;
        askpass = "${pkgs.before-plasma5-drop.libsForQt5.ksshaskpass}/bin/ksshaskpass";
        includes = [ { path = config.sops.secrets.git_user_information.path; } ];
      };
      oh-my-posh.enable = true;
      opencode = {
        enable = true;
        providerPlugins = {
          # To update these custom plugins:
          #   1. Update the git repo.
          #   2. run: `bun install` and `bun run build`
          ai-gateway = {
            pluginPath = "file://${config.home.homeDirectory}/Projects/tmp/opencode-ai-gateway/dist";
          };
          nexus = {
            pluginPath = "file://${config.home.homeDirectory}/Projects/tmp/opencode-nexus-provider/dist";
          };
        };
        mcpServers = {
          caas-kubernetes = {
            type = "remote";
            url = "{file:${config.sops.secrets."mcp/caas-kubernetes/url".path}}";
          };
        };
      };
      utilities.enable = true;
      zellij.enable = true;
    };
  };

  my.browsers = {
    firefox = {
      enable = true;
      theme = "dark";
      defaultSearchEngine = "google";
      enableAppArmorPreparationForUbuntu = true;
      extensions = {
        bitwarden.enable = true;
        plasmaBrowserIntegration = {
          enable = true;
          nativeMessagingHostPackage = pkgs.before-plasma5-drop.libsForQt5.plasma-browser-integration;
        };
        reactDeveloperTools.enable = true;
        uBlockOrigin.enable = true;

        # Sidebery config file: /assets/sidebery.config.json
        # for import into Sidebery:
        #   -> go into the Sidebery settings
        #   -> at the bottom: import addon data
        #   -> select the config file
        # for export from Sidebery:
        #   -> go into the Sidebery settings
        #   -> at the bottom: export addon data (turn OFF "Snapshots" and "Sites icon chache")
        #   -> format the file and replace the old config with the new one
        sidebery.enable = true;
      };
    };
  };

  my.services = {
    handy.enable = true;
  };

  home = {
    packages = with pkgs; [
      gh
      keepassxc
      localsend
      obsidian
      teams-for-linux
      vlc

      my.x86-64-level
    ];

    sessionVariables = {
      GRADLE_USER_HOME = "${config.home.homeDirectory}/.gradle";
    };

    username = vars.user.name;
    homeDirectory = vars.user.home;
    preferXdgDirectories = true;
    stateVersion = "27.05";
  };

  sops.secrets = {
    git_user_information = { };
    "mcp/caas-kubernetes/url" = { };
  };

  sops = {
    age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
    defaultSopsFile = ./secrets.yaml;
    defaultSopsFormat = "yaml";
  };

  # Avoid incompatible MIME databases.
  # - Ubuntu 24.04 / 26.04 still use shared-mime-info 2.4 while nixpkgs is on a newer and incompatible version (2.5.1 as of discovering this problem).
  # - This lead to KDE Plasma not being able to start, because of inheritance cycles when combining Ubuntu's and nixpkgs' shared-mime-infos.
  xdg.mime.sharedMimeInfoPackage = pkgs.before-plasma5-drop.shared-mime-info;

  targets.genericLinux = {
    enable = true;
    # This allows GPU-programs to find the drivers in their expected location.
    # The initial install or occasional driver update require manually running the 'non-nixos-gpu-setup' script.
    # Instructions are printed on activation in the 'checkExistingGpuDrivers' stage.
    # See: https://nix-community.github.io/home-manager/index.xhtml#sec-usage-gpu-non-nixos
    gpu.enable = true;
  };
}
