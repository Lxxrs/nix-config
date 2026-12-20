# My user on every NixOS host.
{ pkgs, ... }:
{
  # Define a user account.
  users.users.lars = {
    isNormalUser = true;
    description = "lars";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.fish;
  };
}
