# Machines I sit in front of (m3-air, t480): GUI apps, dev tools, fonts.
# Works on macOS and NixOS.
{ pkgs, ... }:

{
  # My dotfiles, see home/default.nix
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.lars = ../../home;
  };

  environment.systemPackages = with pkgs; [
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

    # Secrets (sops-nix): edit with `sops edit <file>`, ssh-to-age converts host keys
    age
    sops
    ssh-to-age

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
  ];

  fonts.packages = [
    pkgs.nerd-fonts.jetbrains-mono
    pkgs.source-sans-pro
  ];
}
