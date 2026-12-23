# Settings for every nix-darwin host (Mac).
{ self, ... }:
{
  imports = [
    ./defaults.nix
    ./homebrew.nix
  ];

  # home-manager needs to know where my home folder is
  users.users.lars.home = "/Users/lars";

  # Run garbage collection every day at 03:15.
  nix.gc.interval = {
    Hour = 3;
    Minute = 15;
  };

  # TouchID
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  # Set Git commit hash for darwin-version.
  system.configurationRevision = self.rev or self.dirtyRev or null;
}
