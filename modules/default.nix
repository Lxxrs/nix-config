# modules/default.nix
{
  lib,
  pkgs,
  ...
}:
{
  environment = {
    # Add Nix's fish to /etc/shells so chsh accepts it.
    shells = [
      pkgs.fish
    ];

    # Packages for every host.
    systemPackages = with pkgs; [

      # --- Workstations only (moves to modules/roles/workstation.nix) ---

      # CLI
      asciiquarium
      ast-grep
      broot
      fastfetch
      fish-lsp
      gh
      git-cliff
      git-filter-repo
      jujutsu
      just
      pdfminer
      stow

      # Dev
      astro-language-server
      cargo
      docker
      docker-buildx
      docker-compose
      docker-language-server
      go
      golangci-lint
      gopls
      nodejs
      podman
      tytanic

      # Nix tooling
      deadnix
      nixd
      nixfmt
      nixfmt-tree
      rom
      statix

      # GUI apps
      anki-bin
      discord
      element-desktop
      #firefox
      localsend

      # Misc
      claude-code
      go-task
      kind
      kubectl
      kubectx
      k9s
      lua
      luarocks
      lua-language-server
      minikube
      nmap
      obsidian
      openlogi
      opentofu
      pnpm
      thunderbird
      tshark
      typst
      uv
      vscodium
      yt-dlp
      zig

      # --- Every host, servers too (moves to modules/common/default.nix) ---
      bat
      btop
      curl
      dix
      fd
      fish
      fzf
      git
      jq
      lsd
      mtr
      neovim
      ripgrep
      starship
      tig
      tlrc
      tree
      wget
      yq
      zoxide
    ];

    variables = {
      EDITOR = "nvim";
    };
  };

  fonts.packages = [
    pkgs.nerd-fonts.jetbrains-mono
    pkgs.source-sans-pro
  ];

  nix = {
    # Automatic cleanup using garbage collection
    gc = {
      automatic = true;
      options = lib.mkDefault "--delete-older-than 10d";
    };

    optimise = {
      automatic = true;
    };

    # Necessary for using flakes.
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  programs = {
    # Install Firefox
    #firefox = {
    #  enable = true;
    #  languagePacks = [ "de" "en-US" ];
    #  policies = {
    #
    #};
    #};

    # Enable alternative shell support.
    fish = {
      enable = true;
      shellAbbrs = {
        gco = "git checkout";
        vi = "nvim";
        vim = "nvim";
      };
    };
  };

  # Set your time zone.
  time.timeZone = lib.mkDefault "Europe/Berlin";
}
