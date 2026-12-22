{
  config,
  pkgs,
  lazyvim,
  lib,
  inputs,
  ...
}:

let
  dotfiles = "${config.home.homeDirectory}/nixos-dotfiles/config";
  create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
  configs = {
    #    nvim = "nvim";
    rofi = "rofi";
    waybar = "waybar";
    kitty = "kitty";
    zsh = "zsh";
    wallpapers = "wallpapers";
    mako = "mako";
  };
in
{

  imports = [
    ./modules/pywalfox.nix
    lazyvim.homeManagerModules.default
  ];
  home.file."${config.gtk.gtk2.configLocation}".force = lib.mkForce true;
  programs.lazyvim = {
    enable = true;

    extras = {
      lang.nix.enable = true;
      lang.python = {
        enable = true;
        installDependencies = true; # Install ruff
        installRuntimeDependencies = true; # Install python3
      };
      lang.go = {
        enable = true;
        installDependencies = true; # Install gopls, gofumpt, etc.
        installRuntimeDependencies = true; # Install go compiler
      };
    };

    # Additional packages (optional)
    extraPackages = with pkgs; [
      nixd # Nix LSP
      alejandra # Nix formatter
      statix
      tree-sitter
    ];

    # Only needed for languages not covered by LazyVim extras
    treesitterParsers = with pkgs.vimPlugins.nvim-treesitter-parsers; [
      wgsl # WebGPU Shading Language
      templ # Go templ files
    ];

    plugins = {
      extra-lazy-opts = ''
        return {
          "folke/lazy.nvim",
          opts = {
            readme = { enabled = false },
          },
        }
      '';
    };
  };

  home.username = "vladko";
  home.homeDirectory = "/home/vladko";
  home.sessionPath = [ "$HOME/.local/bin" ];
  programs.git = {
    enable = true;
    settings = {
      user.name = "PresvetiKonio";
      user.email = "vladimirfilipov1234@gmail.com";
    };
  };
  home.stateVersion = "26.05";

  # shells
  programs.bash = {
    enable = true;
    shellAliases = {
      vim = "nvim";
    };
  };

  programs.zsh.enable = false;

  # config files loop
  xdg.configFile = builtins.mapAttrs (name: subpath: {
    source = create_symlink "${dotfiles}/${subpath}";
  }) configs;

  home.file.".config/sway".source = config/sway; # sway is stubborn
  home.file.".zshenv".source = config/.zshenv;
  home.file.".local/bin".source = local/bin;
  home.file.".local/share/fonts".source = local/fonts;

  # in home.nix

  systemd.user.services.taildrop-receive = {
    Unit = {
      Description = "Receive Taildrop files automatically";
      After = [ "network-online.target" ];
    };

    Service = {
      ExecStart = "${pkgs.tailscale}/bin/tailscale file get --loop --verbose --conflict=rename %h/taildrops";
      Restart = "on-failure";
      RestartSec = 5;
    };

    Install = {
      WantedBy = [ "default.target" ];
    };
  };

  # make sure the destination folder exists
  home.file."taildrops/.keep".text = "";

  fonts.fontconfig.enable = true;

  gtk = {
    enable = true;
    theme = {
      name = "Adwaita";
      package = pkgs.gnome-themes-extra;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = 1;
  };

  dconf.enable = true;

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "Adwaita";
      icon-theme = "Papirus-Dark";
    };
  };
  xdg = {
    mimeApps = {
      enable = true;
      defaultApplications = {
        "text/html" = "librewolf.desktop";
        "x-scheme-handler/http" = "librewolf.desktop";
        "x-scheme-handler/https" = "librewolf.desktop";
        "x-scheme-handler/about" = "librewofl.desktop";
        "x-scheme-handler/unknown" = "librewolf.desktop";
      };
    };
    terminal-exec = {
      enable = true;
      settings = {
        default = [ "kitty.desktop" ];
      };
    };
  };

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 10d --keep 10";
    flake = "/home/vladko/nixos-dotfiles";
  };

  programs.pywalfox = {
    enable = true;
    browsers = [
      "firefox"
      "librewolf"
    ]; # default, drop what you don't use
  };

  wayland.windowManager.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    xwayland = true;
    package = pkgs.swayfx;
    checkConfig = false;
    config = null;
  };

  home.packages = with pkgs; [
    #neovim
    vim
    ripgrep
    nil
    nodejs
    gcc
    python3

    kitty

    waybar
    rofi
    pavucontrol
    pywal
    networkmanagerapplet
    slurp
    wayneko
    wl-clipboard
    nerd-fonts.jetbrains-mono
    pamixer
    brillo
    mako
    autotiling-rs
    wdisplays

    zsh
    oh-my-zsh
    zsh-powerlevel10k
    fzf

    thunar
    thunar-volman
    thunar-archive-plugin

    qbittorrent

    fastfetch

    librewolf-bin
    firefox
    #qutebrowser
    #brave-origin
    inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.brave-origin

    cargo

    pywalfox-native

    spotify
    playerctl
    vscodium

    jellyfin-desktop

    ntfs3g
    vesktop

    moonlight-qt
    heroic

    (writeShellApplication {
      name = "ns";
      runtimeInputs = with pkgs; [
        fzf
        nix-search-tv
      ];
      text = builtins.readFile "${pkgs.nix-search-tv.src}/nixpkgs.sh";
    })

    glib
    gsettings-desktop-schemas

    android-tools
  ];
}
