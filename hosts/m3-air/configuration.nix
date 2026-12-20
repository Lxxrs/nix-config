# MacBook Air M3 (nix-darwin)
{
  pkgs,
  ...
}:
let
  username = "lars";
in
{
  environment = {
    # List packages installed in system profile. To search by name, run:
    # $ nix search nixpkgs wget
    systemPackages = with pkgs; [
      colima
      ghostty-bin
      mas
      nixos-rebuild
    ];
  };

  programs = {
    # Deploy latitude-7490 from here, then type the action: switch, test or boot
    fish.shellAliases.deploy-latitude = "nixos-rebuild --flake ~/nix-config#latitude-7490 --target-host latitude-7490 --build-host latitude-7490 --sudo --ask-sudo-password --use-substitutes --no-reexec";

    ssh = {
      extraConfig = ''
        Host latitude-7490
          HostName 192.168.178.7
          User lars
      '';

      # The latitude's SSH host key "/etc/ssh/ssh_host_ed25519_key.pub", so the Mac knows it's really the latitude.
      knownHosts.latitude-7490 = {
        hostNames = [
          "latitude-7490"
          "192.168.178.7"
        ];
        publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOHta6AbrUY0hwJRDCV+PvzT3Fyot3eMoFGf8U83SY5C";
      };
    };
  };

  # The platform the configuration will be used on.
  nixpkgs = {
    hostPlatform = "aarch64-darwin";
  };

  system = {
    primaryUser = username;

    # Used for backwards compatibility, please read the changelog before changing.
    # $ darwin-rebuild changelog
    stateVersion = 6;
  };
}
