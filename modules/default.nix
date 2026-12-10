# modules/default.nix

{
  config,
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
      anki-bin
      asciiquarium
      ast-grep
      bat
      btop
      cargo
      claude-code
      curl
      deadnix
      discord
      docker
      docker-buildx
      docker-compose
      element-desktop
      fastfetch
      fd
      #firefox
      fish
      fish-lsp
      fzf
      git
      git-cliff
      git-filter-repo
      go
      go-task
      jujutsu
      jq
      kind
      kubectx
      k9s
      localsend
      lua
      luarocks
      lua-language-server
      minikube
      mtr
      neovim
      nixd
      nixfmt-tree
      nmap
      obsidian
      openlogi
      opentofu
      pnpm
      ripgrep
      starship
      statix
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
  ];

  nix = {

    # Automatic cleanup using garbage collection
    gc = {
      automatic = true;
      options = "--delete-older-than 10d";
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
  time.timeZone = "Europe/Berlin";

}
