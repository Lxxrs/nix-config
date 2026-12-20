# Settings for every host: macOS and NixOS, workstations and servers.
# Only put something here if a server needs it too.
{ lib, pkgs, ... }:
{
  imports = [
    ./nix.nix
    ./shell.nix
  ];

  # Command-line tools
  environment.systemPackages = with pkgs; [
    bat
    btop
    curl
    dix
    fd
    fish
    fzf
    git
    jq
    lsd
    mtr
    neovim
    ripgrep
    starship
    tig
    tlrc
    tree
    wget
    yq
    zoxide
  ];

  # Set your time zone.
  time.timeZone = lib.mkDefault "Europe/Berlin";
}
