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
    # Add Nix's fish to /etc/shells so chsh accepts it.
    shells = [
      pkgs.fish
    ];

    # List packages installed in system profile. To search by name, run:
    # $ nix search nixpkgs wget
    systemPackages = with pkgs; [
      colima
      ghostty-bin
    ];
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
      "container"
      "incus"
      "kubernetes-cli"
      "lazygit"
      "lua-language-server"
      "mas"
      "mole"
      "anomalyco/tap/opencode-v2"
      "ripgrep" # opencode dependency
    ];

    casks = [
      "actual"
      "balenaetcher"
      "bitwarden"
      "claude"
      "ente-auth"
      "firefox"
      "focusrite-control-2"
      "helium-browser"
      "iina"
      "mullvad-browser"
      "mullvad-vpn"
      "opencode-desktop"
      "orbstack"
      "raspberry-pi-imager"
      "signal"
      "tor-browser"
      "vivaldi"
      "zen"
    ];

    #taps = [
    #];

    masApps = {
      "Home Assistant" = 1099568401;
      "Keynote: Design Presentations" = 361285480;
      #"Manet Music" = 6470928235;
      "Numbers: Make Spreadsheets" = 361304891;
      "Pages: Create Documents" = 361309726;
      "uBlock Origin Lite" = 6745342698;
      "WireGuard" = 1451685025;
    };
  };

  # Automatic cleanup using garbage collection - nix-darwin
  nix.optimise.automatic = true;

  # The platform the configuration will be used on.
  nixpkgs.hostPlatform = "aarch64-darwin";

  system = {
    # Set Git commit hash for darwin-version.
    configurationRevision = self.rev or self.dirtyRev or null;

    defaults = {
      dock = {
        autohide = false;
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
          "/Applications/Nix Apps/VSCodium.app"
          "/Applications/Manet.app"
          "/Applications/Home Assistant.app"
          "/Applications/Claude.app"
          "/Applications/Actual.app"
          #
        ];
      };
      finder.FXPreferredViewStyle = "clmv";
      loginwindow.GuestEnabled = false;
      NSGlobalDomain = {
        AppleICUForce24HourTime = true;
        AppleInterfaceStyle = "Dark";
        KeyRepeat = 2;
      };
    };

    primaryUser = username;

    # Used for backwards compatibility, please read the changelog before changing.
    # $ darwin-rebuild changelog
    stateVersion = 6;
  };
}
