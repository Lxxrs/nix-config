# macOS settings: Dock, Finder, keyboard, appearance.
{
  system = {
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
          "/Applications/Manet.app"
          "/Applications/Nix Apps/Ghostty.app"
          "/Applications/Nix Apps/VSCodium.app"
          "/Applications/Claude.app"
          "/Applications/Hermes Agent.app"
          "/Applications/Vibe.app"
          "/Applications/Rex.app"
          "/Applications/Home Assistant.app"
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

    # Disable boot sound
    startup.chime = false;
  };
}
