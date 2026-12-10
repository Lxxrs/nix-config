# nix-config

Nix flake for my machines.

| Host     | Machine            | System             | Config                            |
| -------- | ------------------ | ------------------ | --------------------------------  |
| `m3-air` | MacBook Air M3     | macOS + nix-darwin | [`hosts/m3-air/`](hosts/m3-air/)  |
| `t480`   | ThinkPad T480      | NixOS              | [`hosts/t480/`](hosts/t480/)      |

Shared packages and settings live in
[`modules/default.nix`](modules/default.nix).

## Layout

```sh
.
├── flake.nix                  # inputs and outputs
├── flake.lock                 # pinned versions of every input
├── modules/
│   └── default.nix           # shared packages + settings
└── hosts/
    ├── m3-air/
    │   └── configuration.nix  # Mac-only packages, Homebrew, macOS defaults
    └── t480/
        ├── configuration.nix  # NixOS only packages and settings
        └── hardware-configuration.nix   # generated, don't edit by hand
```

A package goes in `modules/default.nix` when both machines should have it,
otherwise in the host's `configuration.nix`. On the Mac, prefer nixpkgs and
fall back to Homebrew only when nixpkgs has no macOS build.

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

### Thinkpad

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

## Dev

```sh
# format all nix files
nix fmt .
```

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
