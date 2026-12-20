# Nix itself: flakes, garbage collection, store optimisation.
{ lib, ... }:
{
  nix = {
    # Automatic cleanup using garbage collection.
    # mkDefault, so a host can keep old generations longer (see latitude-7490).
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
}
