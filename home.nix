{
  hostName,
  config,
  pkgs,
  lib,
  ...
}: let
  gdk = pkgs.google-cloud-sdk.withExtraComponents (with pkgs.google-cloud-sdk.components; [
    gke-gcloud-auth-plugin
  ]);
in {
  imports =
    [
      ./programs/zed-editor.nix
      ./programs/zsh.nix
      ./programs/nh.nix
      ./programs/autojump.nix
      ./programs/direnv.nix
      ./programs/fzf.nix

      ./services/mako.nix
      ./services/ollama.nix
    ]
    ++ lib.optionals (hostName == "dm") [
      ./services/kanshi.nix
    ];

  home.username = "dmitry";

  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    package = pkgs.git;

    settings = {
      push.default = "current";
      pull.rebase = true;

      core.editor = "nvim";
      init.defaultBranch = "master";

      color.ui = true;
      help.autocorrect = 1;
      diff.algorithm = "histogram";
      diff.indentHeuristic = true;

      user = {
        name = "Dmitry Migunov";
        email = "migunov.dmitrij@gmail.com";
      };

      commit.gpgsign = true;

      credential = {
        helper = "manager";
        credentialStore = "secretservice";
        gitLabAuthModes = "browser";
      };

      gpg.ssh.allowedSignersFile = "~/.config/git/allowed_signers";
    };

    signing = {
      format = "ssh";
      key = "~/.ssh/id_ed25519.pub";
    };
  };

  programs.zsh.enable = true;
  programs.firefox.enable = true;

  home.packages = with pkgs; [
    pavucontrol
    pamixer

    # Audio and video
    mpv
    strawberry

    sox
    # CLI utilities
    bat
    bc
    claude-code
    croc
    dive
    eza
    fd
    gcc
    git-credential-manager
    handlr-regex
    htop
    httpie
    jq
    libxml2
    miller
    openssl
    pnpm
    rclone
    ripgrep
    sonobuoy
    stern
    talosctl
    tcpdump
    tfenv
    tomlq
    tree
    wrangler
    yq

    # Terminal
    alacritty

    # File manager
    thunar

    # Wayland / Sway
    grim
    slurp
    swappy
    swaycwd
    swayidle
    swaylock-effects
    tofi
    wbg
    wdisplays
    wl-clipboard
    wlr-randr

    # Browser
    google-chrome

    # Development
    (lua.withPackages (ps: [ps.cjson]))
    bun
    cargo
    gnumake
    go
    libpulseaudio
    nixfmt
    nodejs
    perl
    perl5Packages.Carton
    python3
    ruby
    rust-analyzer
    rustc
    stdenv.cc.cc.lib
    uv
    vscode
    zlib

    # Kubernetes
    kubectl
    kubectl-view-secret
    kubectx
    krew
    kubernetes-helm

    # Cloud
    gdk

    # IDE
    jetbrains.idea

    # Communication
    slack
    telegram-desktop

    # Password manager
    enpass
  ] ++ lib.optionals (hostName == "citadele") [openvpn];

  home.sessionVariables = {
    TFENV_CONFIG_DIR = "$HOME/.tfenv";
    SDL_AUDIODRIVER = "pulseaudio";
    LD_LIBRARY_PATH = "${pkgs.lib.makeLibraryPath (with pkgs; [
      stdenv.cc.cc.lib
      zlib
      glib
      libpulseaudio
    ])}";
  };

  home.file = lib.mkMerge [
    # Automatically link all directories from dotfiles/.config
    (lib.mapAttrs' (name: _: {
      name = ".config/${name}";
      value = {
        source = ./dotfiles/.config + "/${name}";
        recursive = true;
      };
    }) (
      lib.filterAttrs (_: type: type == "directory")
        (builtins.readDir ./dotfiles/.config)
    ))

    {
      # Git SSH allowed signers
      ".config/git/allowed_signers".text = ''
        migunov.dmitrij@gmail.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB8yLZEFk83Zbkg20/kq7e3aF2xip9HKIbMhXjpUQ92Q
      '';

      # Bin directory
      "bin" = {
        source = ./dotfiles/bin;
        recursive = true;
      };
    }
  ];

  home.sessionPath = [
    "${config.home.homeDirectory}/.opencode/bin"
  ];

  programs.waybar.enable = true;

  gtk = {
    enable = true;

    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };

    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };

  home.stateVersion = "26.05";
}
