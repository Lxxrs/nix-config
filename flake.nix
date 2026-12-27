{
  description = "Lars' nix flake";

  inputs = {
    # nix-darwin workstations: the version nix-darwin tests every week
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nixpkgs.follows = "nix-darwin/nixpkgs";

    # NixOS workstations
    nixos-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    # NixOS servers (latest stable release)
    nixos-stable.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";

    # Secure Boot for the latitude (pinned to a release)
    lanzaboote.url = "github:nix-community/lanzaboote/v1.2.0";
    lanzaboote.inputs.nixpkgs.follows = "nixos-stable";

    # Secrets: encrypted in the repo, decrypted on the host (see .sops.yaml)
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixos-stable";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Small VMs, for the Forgejo runner on the latitude
    microvm.url = "github:microvm-nix/microvm.nix";
    microvm.inputs.nixpkgs.follows = "nixos-stable";
  };

  outputs =
    inputs@{
      self,
      nix-darwin,
      nixpkgs,
      nixos-unstable,
      nixos-stable,
      ...
    }:
    {
      formatter.aarch64-darwin = nixpkgs.legacyPackages.aarch64-darwin.nixfmt-tree;
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;

      checks = {
        x86_64-linux = {
          t480 = self.nixosConfigurations.t480.config.system.build.toplevel;
          latitude-7490 = self.nixosConfigurations.latitude-7490.config.system.build.toplevel;
        };
        aarch64-darwin.m3-air = self.darwinConfigurations.m3-air.system;
      };

      # MacBook - Build darwin flake using:
      # $ darwin-rebuild build --flake ~/nix-config#m3-air
      darwinConfigurations."m3-air" = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs self; };
        modules = [
          inputs.home-manager.darwinModules.home-manager
          ./modules/common
          ./modules/darwin
          ./modules/roles/workstation.nix
          ./hosts/m3-air/configuration.nix
        ];
      };

      # ThinkPad - Build nixOS flake using:
      # sudo nixos-rebuild switch --flake ~/nix-config#t480
      nixosConfigurations."t480" = nixos-unstable.lib.nixosSystem {
        specialArgs = { inherit inputs self; };
        modules = [
          inputs.home-manager.nixosModules.home-manager
          ./modules/common
          ./modules/nixos
          ./modules/roles/workstation.nix
          ./modules/roles/desktop.nix
          ./hosts/t480/configuration.nix
        ];
      };

      # Dell Latitude 7490 - Deploy from the Mac using (fish abbr: deploy-latitude):
      # $ nixos-rebuild switch --flake ~/nix-config#latitude-7490 --target-host latitude-7490 \
      #     --build-host latitude-7490 --sudo --ask-sudo-password --use-substitutes
      nixosConfigurations."latitude-7490" = nixos-stable.lib.nixosSystem {
        specialArgs = { inherit inputs self; };
        modules = [
          ./modules/common
          ./modules/nixos
          ./modules/roles/server.nix
          ./hosts/latitude-7490/configuration.nix
        ];
      };

    };
}
