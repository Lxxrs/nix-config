# MacBook Air M3 (nix-darwin)
{
  pkgs,
  self,
  ...
}:
let
  username = "lars";
in
{
  environment = {
    # List packages installed in system profile. To search by name, run:
    # $ nix search nixpkgs wget
    systemPackages = with pkgs; [
      colima
      ghostty-bin
      mas
      nixos-rebuild
    ];
  };

  programs = {
    # Deploy latitude-7490 from here, then type the action: switch, test or boot
    fish.shellAliases.deploy-latitude = "nixos-rebuild --flake ~/nix-config#latitude-7490 --target-host latitude-7490 --build-host latitude-7490 --sudo --ask-sudo-password --use-substitutes --no-reexec";

    ssh = {
      extraConfig = ''
        Host latitude-7490
          HostName 192.168.178.7
          User lars
      '';

      # The latitude's SSH host key "/etc/ssh/ssh_host_ed25519_key.pub", so the Mac knows it's really the latitude.
      knownHosts.latitude-7490 = {
        hostNames = [
          "latitude-7490"
          "192.168.178.7"
        ];
        publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOHta6AbrUY0hwJRDCV+PvzT3Fyot3eMoFGf8U83SY5C";
      };
    };
  };

  # if a package isn't available through nix, use homebrew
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
      "astro"
      "container" # newer than nixpkg - https://repology.org/project/container/versions
      "git-annex" # newer than nixpkg - https://repology.org/project/git-annex/versions
      "hermes-agent" # not available as nixpkg
      "incus" # not available for aarch64-darwin - https://search.nixos.org/packages?channel=unstable&query=incus#show=incus
      "iperf3"
      "lazygit" # v0.66 - newer than nixpkg
      "mermaid-cli" # newer than nixpkg - https://repology.org/project/mermaid-cli/versions
      "mole"
      "opencode"
      "poppler" # newer than nixpkg - https://repology.org/project/poppler/versions
      "prek" # newer than nixpkg - https://repology.org/project/prek/versions
      "ripgrep" # opencode dependency
      "tinymist"
      "tree-sitter-cli"
      "typstyle" # newer than nixpkg - https://repology.org/project/typstyle/versions
    ];

    casks = [
      "actual" # not available for aarch64-darwin - https://search.nixos.org/packages?channel=unstable&query=actual#show=actual-client
      "betterdisplay"
      "bitwarden"
      "claude"
      "dangerzone"
      "davit"
      "ente-auth"
      "etcher"
      "firefox"
      "focusrite-control-2"
      "helium-browser" # not available as nixpkg - https://search.nixos.org/packages?channel=unstable&query=helium
      "hermes-desktop" # not available as nixpkg
      "homebrew-app"
      "iina"
      "logseq"
      "mistral-vibe-app"
      "mullvad-browser"
      "mullvad-vpn"
      "opencode-desktop"
      "orbstack" # newer than nixpkg - https://repology.org/project/orbstack/versions
      "podman-desktop"
      "puremac"
      "raspberry-pi-imager" # not available for aarch64-darwin - https://search.nixos.org/packages?channel=unstable&query=rpi-imager#show=rpi-imager
      "rectangle"
      "rex-app"
      "signal" # emojis weird on nixpkg
      "sweet-home3d"
      "tailscale-app"
      "tor-browser"
      "vivaldi" # not available for aarch64-darwin - https://search.nixos.org/packages?channel=unstable&query=vivaldi#show=vivaldi
      "zen" # not available as nixpkg
    ];

    #taps = [
    #];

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

  nix.gc.interval = {
    Hour = 3;
    Minute = 15;
  };

  # The platform the configuration will be used on.
  nixpkgs = {
    hostPlatform = "aarch64-darwin";
  };

  # TouchID
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  system = {
    # Set Git commit hash for darwin-version.
    configurationRevision = self.rev or self.dirtyRev or null;

    defaults = {
      controlcenter = {
        BatteryShowPercentage = true;
      };

      dock = {
        autohide = false;
        show-recents = false;
        persistent-apps = [
          # Launchpad
          "/Applications/Firefox.app"
          "/Applications/Helium.app"
          "/Applications/Zen.app"
          "/Applications/Mullvad Browser.app"
          "/Applications/Tor Browser.app"
          "/Applications/Safari.app"
          "/Applications/Signal.app"
          #"/Applications/Nix Apps/Signal.app"
          "/Applications/Nix Apps/Element.app"
          "/System/Applications/Messages.app"
          "/Applications/Nix Apps/Discord.app"
          "/Applications/Nix Apps/Thunderbird.app"
          "/System/Applications/Mail.app"
          "/System/Applications/Maps.app"
          "/System/Applications/Photos.app"
          "/System/Applications/Calendar.app"
          "/System/Applications/Reminders.app"
          "/System/Applications/Notes.app"
          "/System/Applications/Music.app"
          "/System/Applications/App Store.app"
          "/System/Applications/System Settings.app"
          "/System/Applications/Calculator.app"
          "/System/Applications/Utilities/Activity Monitor.app"
          "/Applications/Nix Apps/Ghostty.app"
          "/Applications/Rex.app"
          "/Applications/Nix Apps/VSCodium.app"
          "/Applications/Manet.app"
          "/Applications/Home Assistant.app"
          "/Applications/Claude.app"
          "/Applications/Vibe.app"
          "/Applications/Actual.app"
          #
        ];
      };

      finder = {
        # always show file extensions (.txt, .nix, ...)
        AppleShowAllExtensions = true;

        FXPreferredViewStyle = "clmv";

        # show full path in the window title
        _FXShowPosixPathInTitle = true;

        # show path bar at the bottom
        ShowPathbar = true;

        # show item count + free space
        ShowStatusBar = true;
      };

      loginwindow = {
        GuestEnabled = false;
      };

      NSGlobalDomain = {
        AppleICUForce24HourTime = true;
        AppleInterfaceStyle = "Dark";
        KeyRepeat = 2;
      };
    };

    primaryUser = username;

    # Disable boot sound
    startup.chime = false;

    # Used for backwards compatibility, please read the changelog before changing.
    # $ darwin-rebuild changelog
    stateVersion = 6;
  };
}
