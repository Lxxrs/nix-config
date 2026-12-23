# The prompt. Settings are in starship.toml, see https://starship.rs/config
{ lib, ... }:
{
  programs.starship = {
    enable = true;
    settings = lib.importTOML ./starship.toml;
  };
}
