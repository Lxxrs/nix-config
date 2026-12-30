# Apps that aren't in nixpkgs (or are newer in Homebrew).
{
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "none"; # "uninstall|zap";
      # Homebrew Bundle now requires explicit confirmation for --cleanup.
      #extraFlags = ["--force-cleanup"];
    };

    enableFishIntegration = true;

    # Formulae to install
    brews = [
      "antoniorodr/memo/memo"
      "steipete/tap/remindctl"
      "astro"
      "colima" # nixpkgs: doesn't build on the Mac - https://github.com/NixOS/nixpkgs/pull/607718
      "container" # newer than nixpkg - https://repology.org/project/container/versions
      "git-annex" # newer than nixpkg - https://repology.org/project/git-annex/versions
      "hermes-agent" # not available as nixpkg
      "hf"
      "hugo"
      "incus" # not available for aarch64-darwin - https://search.nixos.org/packages?channel=unstable&query=incus#show=incus
      "iperf3"
      "lazygit" # v0.66 - newer than nixpkg
      "llama.cpp"
      "mermaid-cli" # newer than nixpkg - https://repology.org/project/mermaid-cli/versions
      "mole"
      "opencode"
      "podman" # nixpkgs: doesn't build on the Mac - https://github.com/NixOS/nixpkgs/pull/607718
      "poppler" # newer than nixpkg - https://repology.org/project/poppler/versions
      "prek" # newer than nixpkg - https://repology.org/project/prek/versions
      "ripgrep" # opencode dependency
      "talosctl" # newer than nixpkg - https://repology.org/project/talosctl/versions
      "tree-sitter-cli"
      "typstyle" # newer than nixpkg - https://repology.org/project/typstyle/versions
    ];

    casks = [
      "actual" # not available for aarch64-darwin - https://search.nixos.org/packages?channel=unstable&query=actual#show=actual-client
      "alt-tab"
      "betterdisplay"
      "bitwarden"
      "claude"
      "claude-code@latest"
      "dangerzone"
      "davit"
      "ente-auth"
      "etcher"
      "firefox"
      "focusrite-control-2"
      "font-fontawesome"
      "helium-browser" # not available as nixpkg - https://search.nixos.org/packages?channel=unstable&query=helium
      "hermes-desktop" # not available as nixpkg
      "homebrew-app"
      "iina"
      "linearmouse" # newer than nixpkg
      "logseq"
      "mistral-vibe-app"
      "mullvad-browser"
      "mullvad-vpn"
      "opencode-desktop"
      "orbstack" # newer than nixpkg - https://repology.org/project/orbstack/versions
      "podman-desktop"
      "proton-pass"
      "puremac"
      "raspberry-pi-imager" # not available for aarch64-darwin - https://search.nixos.org/packages?channel=unstable&query=rpi-imager#show=rpi-imager
      "rectangle"
      "rex-app"
      "secretive"
      "signal" # emojis weird on nixpkg
      "stats" # newer than nixpkg
      "sweet-home3d"
      "tailscale-app"
      "tor-browser"
      "ungoogled-chromium"
      "vivaldi" # not available for aarch64-darwin - https://search.nixos.org/packages?channel=unstable&query=vivaldi#show=vivaldi
      "vlc"
      "zen" # not available as nixpkg
    ];

    taps = [
      "antoniorodr/memo"
    ];

    masApps = {
      "Home Assistant" = 1099568401;
      "Keynote: Design Presentations" = 361285480;
      "Magnet" = 441258766;
      "Manet Music" = 6470928235;
      "Numbers: Make Spreadsheets" = 361304891;
      "Pages: Create Documents" = 361309726;
      "Shazam" = 897118787;
      "uBlock Origin Lite" = 6745342698;
      "WireGuard" = 1451685025;
      "Xcode" = 497799835;
    };
  };
}
