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
    gh
    git-cliff
    git-filter-repo
    jujutsu
    just
    pdfminer

    # Dev
    cargo
    docker
    docker-buildx
    docker-compose
    go
    golangci-lint
    nodejs
    podman
    tytanic

    # Language servers, one for each vim.lsp.enable in home/nvim/init.lua
    ansible-language-server
    astro-language-server
    bash-language-server
    docker-language-server
    fish-lsp
    gopls
    jinja-lsp
    lua-language-server
    ruff
    tailwindcss-language-server
    tinymist
    ty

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
