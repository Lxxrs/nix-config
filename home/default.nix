# My dotfiles, for every machine I sit in front of (m3-air, t480).
{
  imports = [
    ./starship.nix
    ./fish.nix
  ];

  # Original config files, linked as they are
  xdg.configFile."ghostty/config.ghostty".source = ./ghostty/config.ghostty;

  # The home-manager release I started with. Don't change it on updates.
  home.stateVersion = "27.05";
}
