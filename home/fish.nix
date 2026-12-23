# fish: what only I need. The basics for every host are in modules/common/shell.nix.
{ lib, pkgs, ... }:
{
  programs.fish = {
    enable = true;

    # Runs in every fish, scripts included
    shellInit = ''
      fish_add_path --path ~/.local/bin
    ''
    + lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''

      set -gx PNPM_HOME ~/Library/pnpm
      fish_add_path --path $PNPM_HOME/bin

      # OrbStack: command-line tools and completions
      test -f ~/.orbstack/shell/init2.fish; and source ~/.orbstack/shell/init2.fish
    '';

    # Runs only when I open a terminal
    interactiveShellInit = "fastfetch";
  };

  # Completions for tools that don't bring their own
  xdg.configFile."fish/completions" = {
    source = ./fish/completions;
    recursive = true;
  };
}
