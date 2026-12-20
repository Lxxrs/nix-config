# Secure Boot with my own keys, via lanzaboote.
# The keys live in /var/lib/sbctl on the latitude (created once with `sbctl create-keys`).
{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  # lanzaboote replaces the systemd-boot module. Its boot menu still takes
  # editor = false and configurationLimit = 10 from roles/server.nix.
  boot.loader.systemd-boot.enable = lib.mkForce false;

  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };

  # For checking and troubleshooting Secure Boot
  environment.systemPackages = [ pkgs.sbctl ];
}
