# nix-config

Nix flake for my machines.

| Host            | Machine            | System             | Role        | nixpkgs            | Config                                          |
| --------------- | ------------------ | ------------------ | ----------- | ------------------ | ----------------------------------------------- |
| `m3-air`        | MacBook Air M3     | macOS + nix-darwin | workstation | `nixpkgs-unstable` | [`hosts/m3-air/`](hosts/m3-air/)                |
| `t480`          | ThinkPad T480      | NixOS              | workstation | `nixos-unstable`   | [`hosts/t480/`](hosts/t480/)                    |
| `latitude-7490` | Dell Latitude 7490 | NixOS (headless)   | server      | `nixos-26.11`      | [`hosts/latitude-7490/`](hosts/latitude-7490/)  |

## Layout

```sh
.
├── flake.nix                      # inputs, outputs, which modules each host gets
├── flake.lock                     # pinned versions of every input
├── prek.toml                      # git hooks: format + lint on commit, flake check on push
├── modules/
│   ├── common/                    # every host (macOS + NixOS, workstation + server)
│   │   ├── default.nix            #   small CLI set, time zone
│   │   ├── nix.nix                #   flakes, garbage collection, store optimisation
│   │   └── shell.nix              #   fish, EDITOR, abbreviations
│   ├── darwin/                    # every Mac
│   │   ├── default.nix            #   TouchID for sudo, gc schedule, config revision
│   │   ├── defaults.nix           #   macOS settings: Dock, Finder, keyboard
│   │   └── homebrew.nix           #   brews, casks, Mac App Store apps
│   ├── nixos/                     # every NixOS host
│   │   ├── boot.nix               #   systemd-boot
│   │   ├── locale.nix             #   English language, German formats and keymap
│   │   └── users.nix              #   my user (fish as shell)
│   └── roles/
│       ├── workstation.nix        # machines I sit in front of: GUI apps, dev tools, fonts
│       ├── desktop.nix            # NixOS with a screen: sound (pipewire), printing
│       └── server.nix             # headless: SSH keys only, watchdog, no docs, never sleep, weekly gc
└── hosts/
    ├── m3-air/configuration.nix   # Mac-only packages, deploy alias, SSH to the latitude
    ├── t480/
    │   ├── configuration.nix      # GNOME, Steam, containers, host packages
    │   └── hardware-configuration.nix    # generated, don't edit by hand
    └── latitude-7490/
        ├── configuration.nix      # disk encryption + TPM, battery, lid, fwupd
        └── hardware-configuration.nix    # generated, don't edit by hand
```

| Host            | common | darwin | nixos | workstation | desktop | server |
| --------------- | :----: | :----: | :---: | :---------: | :-----: | :----: |
| `m3-air`        |   ✓    |   ✓    |       |      ✓      |         |        |
| `t480`          |   ✓    |        |   ✓   |      ✓      |    ✓    |        |
| `latitude-7490` |   ✓    |        |   ✓   |             |         |   ✓    |

### Where does something go?

1. `modules/common/` only holds what **every** host needs, the server included. If only machines with a screen need it, it goes in a role.
2. Roles decide what a host *is*. A host file only holds hardware and things true for that one machine.
3. A shared module sets values a host may override with `lib.mkDefault`. A host sets plain values.
4. On the Mac, prefer nixpkgs. Fall back to Homebrew only when nixpkgs has no macOS build or is clearly behind, and say why in a comment.

## Quick Start

### MacBook

```sh
# Update
nix flake update --flake ~/nix-config
```

```sh
# Build
darwin-rebuild build --flake ~/nix-config#m3-air
```

```sh
# Apply
sudo darwin-rebuild switch --flake ~/nix-config#m3-air
```

```sh
# All three together
nix flake update --flake ~/nix-config && darwin-rebuild build --flake ~/nix-config#m3-air && sudo darwin-rebuild switch --flake ~/nix-config#m3-air
```

```sh
# Rollback
sudo darwin-rebuild --rollback
```

### ThinkPad

```sh
# Update
nix flake update --flake ~/nix-config
```

```sh
# Build
nixos-rebuild build --flake ~/nix-config#t480
```

```sh
# Apply
sudo nixos-rebuild switch --flake ~/nix-config#t480
```

```sh
# All three together
nix flake update --flake ~/nix-config && nixos-rebuild build --flake ~/nix-config#t480 && sudo nixos-rebuild switch --flake ~/nix-config#t480
```

```sh
# Rollback
sudo nixos-rebuild switch --rollback
```

### Latitude 7490

Headless server, deployed from the Mac. It builds on the latitude itself.

`deploy-latitude` is a shell alias on the Mac for `nixos-rebuild --flake ~/nix-config#latitude-7490 --target-host latitude-7490 --build-host latitude-7490 --sudo --ask-sudo-password --use-substitutes --no-reexec`. Add the action at the end:

```sh
# Try it: active right away, but a reboot undoes it (no boot entry). Run switch once it works
deploy-latitude test
```

```sh
# Apply for good
deploy-latitude switch
```

```sh
# Takes effect at the next reboot
deploy-latitude boot
```

```sh
# Undo the last deploy
deploy-latitude --rollback switch
```

```sh
# What changed: after test (running vs. booted version) / after switch (last generation)
ssh -t latitude-7490 dix diff /run/booted-system /run/current-system
ssh -t latitude-7490 dix last
```

```sh
# Any failed services?
ssh latitude-7490 systemctl --failed
```

```sh
# Did the kernel change? If the two paths differ, reboot
ssh latitude-7490 readlink /run/booted-system/kernel /run/current-system/kernel
ssh -t latitude-7490 sudo reboot
```

#### Secure Boot and disk unlock

Secure Boot is on, with my own keys via [lanzaboote](https://github.com/nix-community/lanzaboote) (`secure-boot.nix`). The firmware only boots images signed with these keys, plus Microsoft's for firmware parts. The keys live in `/var/lib/sbctl` on the latitude, readable only by root. They're never in this repo.

Both LUKS drives (root and swap) unlock with the TPM at boot, so the latitude reboots without anyone at the keyboard. The passphrase still works as a fallback. The TPM key is bound to PCR 0 (firmware code) and PCR 7 (Secure Boot state and enrolled keys): after a BIOS update, with Secure Boot turned off or with other keys enrolled, the TPM refuses and the passphrase is needed.

```sh
# Secure Boot on, own keys enrolled?
ssh -t latitude-7490 sudo sbctl status       # Setup Mode: ✓ Disabled, Secure Boot: ✓ Enabled
ssh -t latitude-7490 sudo sbctl verify       # everything signed, except files starting with kernel-
```

If it asks for the passphrase again (after every BIOS update, or Secure Boot settings changed), type it at the laptop once, then enroll again:

```sh
ssh -t latitude-7490 sudo systemd-cryptenroll --wipe-slot=tpm2 --tpm2-device=auto --tpm2-pcrs=0+7 /dev/disk/by-uuid/55abd943-c4ed-4b66-941a-d0bedc299cdd
ssh -t latitude-7490 sudo systemd-cryptenroll --wipe-slot=tpm2 --tpm2-device=auto --tpm2-pcrs=0+7 /dev/disk/by-uuid/25e69b27-23eb-4fd8-8093-34482c052c6a
```

```sh
# List the key slots of a drive: should show password + tpm2
ssh -t latitude-7490 sudo systemd-cryptenroll /dev/disk/by-uuid/55abd943-c4ed-4b66-941a-d0bedc299cdd
```

If it doesn't boot with Secure Boot on: turn Secure Boot off in the BIOS (F2). It then boots as before, and the enrolled keys stay. After a reinstall, create new keys with `sbctl create-keys` and enroll them again: BIOS → Secure Boot → Expert Key Management → delete only the PK (Setup Mode), then `sbctl enroll-keys --microsoft`.

#### Firmware updates

fwupd refreshes the list of available firmware by itself; installing stays manual:

```sh
ssh -t latitude-7490 fwupdmgr get-updates
ssh -t latitude-7490 sudo fwupdmgr update
```

With Secure Boot on, BIOS updates through fwupd may be refused, because its EFI helper isn't signed with my keys. Then use Dell's own update path (F12 boot menu or a USB stick). After a BIOS update, check that the next boot still unlocks without the passphrase, and enroll the TPM again if it doesn't.

## Secrets

Encrypted with sops, decrypted on the host by sops-nix into `/run/secrets/<name>` (RAM only).

- `.sops.yaml`: which keys can decrypt which file
- `hosts/<host>/secrets.yaml`: the encrypted secrets (safe to commit)
- `hosts/<host>/sops.nix`: which secrets the host gets

Keys: my age key on the Mac (`~/Library/Application Support/sops/age/keys.txt`, backup in Bitwarden) and each host's `/etc/ssh/ssh_host_ed25519_key`.

- Edit (from the repo root): `sops edit hosts/latitude-7490/secrets.yaml`
- Use a secret: declare `sops.secrets."name" = { owner = "…"; };` and point the service at `config.sops.secrets."name".path`
- New host or reinstall (new host key): get the recipient with `ssh <host> cat /etc/ssh/ssh_host_ed25519_key.pub | ssh-to-age`, update `.sops.yaml`, then `sops updatekeys hosts/<host>/secrets.yaml`
- Lost Mac key: restore it from Bitwarden. Without it, secrets can't be edited, only replaced.

## Dev

```sh
# Install the git hooks once per clone (format + lint on commit, flake check on push)
prek install
```

```sh
# Evaluate all three hosts, nothing gets built (~20 s)
nix flake check --all-systems --no-build
```

```sh
# Format all nix files
nix fmt .
```

### Checking a refactor

A refactor (moving code around) must not change any host. Every host has a hash that changes with every setting, package and list order. Record the hashes before and compare after:

```sh
nix flake check path:. --all-systems --no-build 2>&1 | grep 'evaluated to' > /tmp/before.txt
# ... refactor ...
nix flake check path:. --all-systems --no-build 2>&1 | grep 'evaluated to' > /tmp/after.txt
diff /tmp/before.txt /tmp/after.txt   # no output = nothing changed
```

`path:.` ignores git, so the Mac's hash doesn't change with every commit (it embeds the git revision otherwise). It also sees untracked files, so `git add` new files before committing. A plain `nix flake check` catches that.

## Usage

### Package Search

```sh
# Nix Packages
nix search nixpkgs package-name
```

```sh
# Brew
brew search package-name
```

```sh
# Mac App Store
mas search package-name
```
