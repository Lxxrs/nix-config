# My dotfiles, for every machine I sit in front of (m3-air, t480).
{ config, ... }:
{
  imports = [
    ./starship.nix
    ./fish.nix
  ];

  xdg.configFile = {
    # Original config files, linked as they are
    "ghostty/config.ghostty".source = ./ghostty/config.ghostty;

    # Neovim is a live link into this repo: edits work without a switch, and
    # vim.pack can update its lock file. The repo has to be in ~/nix-config.
    "nvim".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix-config/home/nvim";
  };

  # The home-manager release I started with. Don't change it on updates.
  home.stateVersion = "27.05";
}
