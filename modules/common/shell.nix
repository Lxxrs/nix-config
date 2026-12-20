# fish as the shell, neovim as the editor.
{ pkgs, ... }:
{
  environment = {
    # Add Nix's fish to /etc/shells so chsh accepts it.
    shells = [
      pkgs.fish
    ];

    variables = {
      EDITOR = "nvim";
    };
  };

  programs.fish = {
    # Enable alternative shell support.
    enable = true;
    # Set shell abbreviations
    shellAbbrs = {
      gco = "git checkout";
      vi = "nvim";
      vim = "nvim";
    };
  };
}
