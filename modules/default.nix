# modules/default.nix
{
  config,
  pkgs,
  ...
}:
{
  # Packages for every host.
  environment.systemPackages = with pkgs; [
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

  fonts.packages = [
    pkgs.nerd-fonts.jetbrains-mono
  ];

  nix = {

    # Automatic cleanup using garbage collection
    gc = {
      automatic = true;
      options = "--delete-older-than 10d";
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
    };

  };

}
