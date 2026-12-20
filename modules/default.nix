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
      # CLI
      asciiquarium
      ast-grep
      bat
      broot
      btop
      curl
      fastfetch
      fd
      fish
      fish-lsp
      fzf
      gh
      git
      git-cliff
      git-filter-repo
      jujutsu
      just
      jq
      lsd
      pdfminer
      stow
      zoxide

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
      dix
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
      mtr
      neovim
      nmap
      obsidian
      openlogi
      opentofu
      pnpm
      ripgrep
      starship
      thunderbird
      tig
      tlrc
      tree
      tshark
      typst
      uv
      vscodium
      wget
      yq
      yt-dlp
      zig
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
