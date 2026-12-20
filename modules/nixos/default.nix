# Settings for every NixOS host.
{
  imports = [
    ./boot.nix
    ./locale.nix
    ./users.nix
  ];
}
