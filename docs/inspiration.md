# Inspiration

Nix configs and guides I learned from, sorted by what you'd look for. "Here" says where this repo uses it.

- Took code or settings from somewhere? Name the source in a comment next to the code.
- Made a decision because of one? The decision record links to it.
- An idea to try later? That's an issue.
- Everything else worth opening again goes in this list.

Repos last read on 2026-12-19/20, mostly the README, `flake.nix` and the folder layout.

## Structure: hosts, roles, modules

| Source | Look at it for | Here |
| --- | --- | --- |
| [elliottminns/dotfiles](https://github.com/elliottminns/dotfiles) | About 12 machines generated from one host list, `workstation-base.nix` / `server.nix` roles, disko per machine, sops, home-manager as a NixOS module | the same idea in `modules/roles/` |
| [librephoenix/nixos-config](https://codeberg.org/librephoenix/nixos-config) | Profiles/roles | `modules/roles/` |
| [davidak/nixos-config](https://codeberg.org/davidak/nixos-config) | Profiles/roles, a stable base with unstable for a few packages | |
| [ironicbadger/nix-config](https://github.com/ironicbadger/nix-config) | `hosts/common` shared by darwin and NixOS, `just build` / `switch` / `remote` | |
| [stuxf/nix-config](https://github.com/stuxf/nix-config) | One Mac + one NixOS box, stable 26.11 + an unstable overlay, host folders split by concern (apps, dev, gaming, system-defaults) | |
| [EmergentMind/nix-config](https://codeberg.org/EmergentMind/nix-config) | `hosts/common/core` for every host plus optional modules, secrets in a separate private repo ([starter](https://codeberg.org/EmergentMind/nix-config-starter)) | |
| [mitchellh/nixos-config](https://github.com/mitchellh/nixos-config) | A small `mkSystem` helper to avoid repeating host blocks | |
| [totoroot/dotfiles](https://github.com/totoroot/dotfiles) | `hosts/registry.nix` (one host list), a `check-fleet` script, prek, SOPS | |
| [tfc/nixos-configs](https://github.com/tfc/nixos-configs) | Many tiny single-purpose modules (`no-docs.nix`, `remote-deployable.nix`, `auto-upgrade.nix` with a reboot window), folders picked up by name through `sysmodule-flake`, disko, lanzaboote, nixos-facter | |
| [Misterio77/nix-starter-configs](https://github.com/Misterio77/nix-starter-configs) | A minimal starting layout | |
| [juspay/nixos-unified-template](https://github.com/juspay/nixos-unified-template) | One template for darwin + NixOS + home-manager | |

## macOS

| Source | Look at it for | Here |
| --- | --- | --- |
| [ryan4yin/nix-darwin-kickstarter](https://github.com/ryan4yin/nix-darwin-kickstarter) | A beginner template for nix-darwin | |
| [torgeir/nix-darwin](https://github.com/torgeir/nix-darwin) | darwin on stable `nixpkgs-26.05-darwin` with unstable as `pkgs.unstable`, modules split by concern (apps, nix-core, system, host-users) | |

## The dendritic pattern and flake-parts

| Source | Look at it for | Here |
| --- | --- | --- |
| [mightyiam/dendritic](https://github.com/mightyiam/dendritic) | The pattern explained | |
| [Goxore/nixconf](https://github.com/Goxore/nixconf) | The pattern **without** flake-parts: a small `lib/frame.nix` imports every `.nix` file under `modules/` (skipping files starting with `_`), split into `features/` and `hosts/` | |
| [Keenan/nix-config](https://codeberg.org/Keenan/nix-config) | Started with profiles, later moved to dendritic (flake-parts + import-tree), nixos-anywhere | |
| [Scrumplex/flake](https://codeberg.org/Scrumplex/flake) | srvos, nh, moving to dendritic | |

## Servers and services

| Source | Look at it for | Here |
| --- | --- | --- |
| [nix-community/srvos](https://github.com/nix-community/srvos) | Ready-made server defaults; `nixos/server/default.nix` and `nixos/common/` work as a checklist | `modules/roles/server.nix` |
| [DimitriosNicolay/nix-config](https://github.com/DimitriosNicolay/nix-config) | One homelab server on unstable, sops-nix, one file per service (caddy, immich, paperless, samba, syncthing, tailscale): a good template for the latitude's services | |
| [badele/nix-homelab](https://github.com/badele/nix-homelab) | Everything encrypted except the one server that must boot unattended, docs generated with `just`, borg backups, monitoring | |
| [notthebee/nix-config](https://git.notthebe.ee/notthebee/nix-config) | justfile deploys, generated docs for the services, `system.autoUpgrade` from a self-hosted git with signed commits | |
| [nix-community/lanzaboote](https://github.com/nix-community/lanzaboote) | Secure Boot for NixOS, guides in `docs/getting-started/` | `hosts/latitude-7490/secure-boot.nix` |
| [Misterio77/Foundry](https://github.com/Misterio77/Foundry) | lanzaboote (Secure Boot), tailscale/headscale | |

## Deploying and updating

| Source | Look at it for | Here |
| --- | --- | --- |
| [BlastboomStrice/SelfHostedPlan](https://codeberg.org/BlastboomStrice/SelfHostedPlan) | comin: the server pulls its config from git itself (pull-based deploys) | |
| [DAWO/DAWO-Core](https://codeberg.org/DAWO/DAWO-Core) | comin as well | |
| [NyCodeGHG/dotfiles](https://github.com/NyCodeGHG/dotfiles) | Many servers via colmena (`buildOnTarget`), agenix, NixOS VM tests in `checks`, Terraform for DNS, Renovate | |
| [louboecker/dotfiles](https://github.com/louboecker/dotfiles) | Servers on stable + an unstable input, colmena, agenix, `common.nix` with `trusted-users = [ "@wheel" ]` and gc `--delete-generations +3` | |
| [ryan4yin/nix-config](https://github.com/ryan4yin/nix-config) | colmena, evaluation tests run with `just test` | |
| [dustinlyons/nixos-config](https://github.com/dustinlyons/nixos-config) | Weekly flake update in CI | |

## Checks and hooks

| Source | Look at it for | Here |
| --- | --- | --- |
| [cachix/git-hooks.nix](https://github.com/cachix/git-hooks.nix) | Git hooks defined in Nix (uses prek), also run by `nix flake check` | |
| [felschr/nixos-config](https://github.com/felschr/nixos-config) | `nixos-26.11` + unstable inputs, pre-commit as a flake check, devShell | |
| [tfc/heise-nix](https://github.com/tfc/heise-nix) | Small teaching examples, including a devShell | |

## Guides and lists

- [nix.dev best practices](https://nix.dev/guides/best-practices): avoid `rec` and top-level `with`, no `<nixpkgs>` lookup paths, set nixpkgs `config` explicitly.
- [NixOS manual as Markdown](https://mddocs.nix.center): manual, options and release notes per release, as small pages.
- [nixos-and-flakes-book](https://github.com/ryan4yin/nixos-and-flakes-book): the modularization and remote-deployment chapters. Recommends deploying as root over SSH.
- [tonybanters/nixos-from-scratch](https://github.com/tonybanters/nixos-from-scratch)
- [awesome-nix](https://github.com/nix-community/awesome-nix)

## Interesting to read, too much to adopt

- [iynaix/dotfiles](https://github.com/iynaix/dotfiles): a large, framework-like config.
- [jakehamilton/config](https://github.com/jakehamilton/config): built on snowfall-lib, a framework.
