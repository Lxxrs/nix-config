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
├── .sops.yaml                     # which keys can decrypt which secrets file
├── docs/
│   ├── decisions/                 # why things are the way they are
│   └── inspiration.md             # configs and guides this repo learned from
├── home/                          # my dotfiles on the workstations (home-manager)
│   ├── default.nix                #   what gets loaded, links to original files
│   ├── fish.nix, fish/            #   PATH, start-up, completions
│   ├── ghostty/                   #   original config file
│   ├── nvim/                      #   original config, live link
│   └── starship.nix, .toml        #   prompt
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
        ├── secure-boot.nix        # lanzaboote, keys in /var/lib/sbctl
        ├── sops.nix               # sops-nix: decrypts secrets.yaml with the host key
        ├── secrets.yaml           # encrypted secrets
        ├── monitoring.nix         # Prometheus, exporters, Grafana
        ├── probes.nix             # is it up? websites, services, certificates, domains
        ├── alerts.nix             # alert rules, Alertmanager → Matrix, healthchecks.io
        ├── dashboards/            # Grafana dashboards as JSON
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
4. Settings in my home folder go in `home/`. Programs without a config go in the package list of a role.
5. A Mac app comes from wherever its version is newest. Check nixpkgs and Homebrew before adding one, and say why in a comment if it's Homebrew. If both are equal, take nixpkgs. Programs the t480 needs too stay in nixpkgs, because Homebrew only runs on the Mac.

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

## Dotfiles

home-manager links the files from `home/` into my home folder on the Mac and the ThinkPad, with every switch. The latitude doesn't get them. Why home-manager: [decision 0007](docs/decisions/0007-manage-dotfiles-with-home-manager.md).

| Program        | How                                               | After a change   |
| -------------- | ------------------------------------------------- | ---------------- |
| fish, Starship | Nix options                                       | switch           |
| Ghostty        | the original file, linked                         | switch           |
| Neovim         | live link: `~/.config/nvim` is `home/nvim` itself | reopen Neovim    |

- New program: start with its original file, one line under `xdg.configFile` in `home/default.nix`.
- New language server: `vim.lsp.enable` in `home/nvim/init.lua`, and its package in `modules/roles/workstation.nix`.
- Update the Neovim plugins with `:lua vim.pack.update()`, then commit `nvim-pack-lock.json`.
- A program wants to add a line to `config.fish`? It can't. Put the line in `home/fish.nix`.
- A switch stops with "would be clobbered": a file is in the way that home-manager didn't create. Move it away and switch again.
- The repo has to be in `~/nix-config`, or the Neovim link points nowhere.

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

| Secret (latitude)                            | Used by                                                                             |
| -------------------------------------------- | ----------------------------------------------------------------------------------- |
| `grafana/secret_key`                         | Grafana, encrypts what it stores. Never change it.                                  |
| `grafana/admin_password`                     | Grafana, only at its very first start (see Monitoring)                              |
| `fritzbox/password`                          | fritz exporter, FRITZ!Box user `prometheus`                                         |
| `homeassistant/token`                        | Prometheus, long-lived token of the Home Assistant user `prometheus`                |
| `matrix/user`, `matrix/room`, `matrix/token` | matrix-alertmanager: the bot, the room's internal ID, the bot's access token        |
| `matrix/bridge_secret`                       | Alertmanager → matrix-alertmanager, any random password                             |
| `healthchecks/uuid`                          | Alertmanager, the last part of the ping URL on healthchecks.io                      |
| `probes/*`                                   | Prometheus: what to check (see Uptime checks). Private, because this repo is public |

## Monitoring

Prometheus on the latitude collects metrics, Grafana shows them: <http://192.168.178.7:3000>, user `lars`, password in Bitwarden. Everything is in `hosts/latitude-7490/monitoring.nix`. Prometheus and the exporters on the latitude only listen on localhost; only Grafana (port 3000) is open to the LAN.

| Job             | Target          | Where the metrics come from                                                                       |
| --------------- | --------------- | ------------------------------------------------------------------------------------------------- |
| `node`          | `latitude-7490` | node exporter on the latitude                                                                     |
| `node`          | `opnsense`      | `os-node_exporter` plugin on `192.168.1.1:9100`, a LAN firewall rule allows only the latitude     |
| `smartctl`      | `latitude-7490` | smartctl exporter: SSD health                                                                     |
| `fritz`         | `fritzbox`      | fritz exporter on the latitude → TR-064 of the FRITZ!Box, user `prometheus`, every 60 s           |
| `snmp`          | `crs310`        | SNMP exporter on the latitude → CRS310, SNMP v2c `public`, read-only, only from `192.168.178.7`   |
| `homeassistant` | `raspi5`        | Home Assistant's Prometheus integration (`prometheus:` in `configuration.yaml`), every 60 s       |

```sh
# On the latitude: all targets up?
curl -s localhost:9090/api/v1/targets | jq -r '.data.activeTargets[] | "\(.labels.job) \(.labels.instance) \(.health) \(.lastError)"'
```

Adding a target:

- Another machine with a node exporter on port 9100: one line in `nodeHosts`.
- Another exporter on the latitude: enable it under `services.prometheus.exporters.<name>` with `listenAddress = "127.0.0.1"`, then add a job with `target "<name>" (local exporters.<name>.port)`.
- A secret for it (password, token): declare it in `monitoring.nix` next to the exporter, owned by the user the exporter runs as.

Grafana's admin password from sops only counts at Grafana's first start, when it creates its database. Changing it later in `secrets.yaml` doesn't change the login; that needs `grafana cli admin reset-admin-password`.

### Dashboards

Every JSON file in `hosts/latitude-7490/dashboards/` is loaded when Grafana starts. Changes made in the web UI can't be saved. To change or add one: edit it in the UI, export it as JSON, save it into the folder (each dashboard needs its own `uid`), commit, deploy.

| File                                                       | Source                                                                                     |
| ---------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| `node-exporter-full.json`, `node-exporter-bsd.json`        | [rfmoz/grafana-dashboards](https://github.com/rfmoz/grafana-dashboards), commit `379822b`  |
| `fritz-exporter-overview.json`, `fritz-exporter-home.json` | [pdreker/fritz_exporter](https://github.com/pdreker/fritz_exporter) `misc/grafana`, v4.0.3 |
| `crs310.json`, `raspi5.json`, `status.json`                | written for this repo                                                                      |

To update a pinned dashboard, download it again from a newer commit, look at the diff, commit. Keep the fritz dashboards on the exporter version nixpkgs ships.

### Uptime checks

`probes.nix` checks from the outside whether things answer; the "Status" dashboard shows the result. The names are lists in `secrets.yaml`, because this repo is public:

| List in `secrets.yaml`  | Entries look like              | What is checked                                                      |
| ----------------------- | ------------------------------ | -------------------------------------------------------------------- |
| `probes/websites`       | `https://example.com`          | every minute: loads, certificate valid. For public sites             |
| `probes/services`       | `https://jellyfin.example.com` | the same, for services at home. A login page (401, 403) counts as up |
| `probes/domains_owned`  | `example.com`                  | every hour: still in the DNS, days until it expires                  |
| `probes/domains_wanted` | `example.com`                  | every hour: gone from the DNS, so free or about to be                |

```yaml
# sops edit hosts/latitude-7490/secrets.yaml
probes:
    websites: |
        - targets:
            - https://example.com
            - https://www.example.com
```

- All four lists must exist. An empty one is `[]`.
- Prometheus notices a changed list by itself after a deploy.
- A domain with umlauts goes in as punycode (`xn--…`).
- "Gone from the DNS" also happens when a domain is registered but not in use, so check at the registrar before celebrating. `.de` and some other endings don't publish an expiry date.

### Alerts

Prometheus checks the rules in `alerts.nix` every minute. Alertmanager sends each alert to a Matrix room and "Resolved" when it's over. An alert that keeps firing is repeated every 12 hours (`DomainFree`: every week). If Matrix can't be reached, Alertmanager keeps trying.

| Alert                                                              | Fires when                                                                       |
| ------------------------------------------------------------------ | -------------------------------------------------------------------------------- |
| `TargetDown`                                                       | Prometheus can't scrape a target for 5 minutes                                   |
| `HostDown`                                                         | a machine without an exporter (`pingHosts`) doesn't answer to ping for 5 minutes |
| `SiteDown`                                                         | a website or service doesn't load for 5 minutes                                  |
| `CertificateExpiring`                                              | a certificate has less than 10 days left                                         |
| `DomainFree`                                                       | a wanted domain is gone from the DNS, twice in a row                             |
| `OwnDomainGone`, `OwnDomainExpiring`                               | one of my domains is gone from the DNS, or expires within 30 days                |
| `DomainCheckBroken`                                                | the DNS lookup itself fails for 3 hours                                          |
| `DiskAlmostFull`, `RaspiDiskAlmostFull`                            | less than 15 % free for 15 minutes                                               |
| `SmartFailed`, `SsdWornOut`                                        | a disk fails its SMART check, or has used over 80 % of its rated writes          |
| `SystemdUnitFailed`                                                | a systemd unit on the latitude has failed for 5 minutes                          |
| `TemperatureHigh`, `RaspiTemperatureHigh`, `SwitchTemperatureHigh` | for 10 minutes: latitude over 90 °C, raspi5 over 80 °C, CRS310 over 70 °C        |
| `Watchdog`                                                         | always. It pings healthchecks.io, which raises the alarm when the pings stop     |

```sh
# On the latitude: what is firing right now?
curl -s localhost:9090/api/v1/alerts | jq -r '.data.alerts[] | "\(.labels.alertname) \(.labels.instance) \(.state)"'

# Test alert: arrives within a minute, "Resolved" follows 5 to 10 minutes later
curl -s -XPOST localhost:9093/api/v2/alerts -H 'Content-Type: application/json' -d '[{"labels":{"alertname":"TestAlert","instance":"latitude-7490","severity":"warning"},"annotations":{"description":"If you can read this, alerts work."}}]'
```

- Silence an alert (maintenance, a known problem): Grafana → Alerting → Silences, data source "Alertmanager".
- Add a rule: one more `(rule "Name" "severity" "how long" "expression" "text")` in `alerts.nix`. Names must be unique.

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
# Which one is newer? First my nixpkgs, then Homebrew
nix eval --raw ~/nix-config#darwinConfigurations.m3-air.pkgs.package-name.version
brew info package-name
```

```sh
# Mac App Store
mas search package-name
```

### Release

When a topic is finished and deployed. The counter starts at 1 again every month.

```sh
git cliff --tag 26.12.1 -o CHANGELOG.md
git add CHANGELOG.md
git commit -m "chore(release): 26.12.1"
git tag -a 26.12.1 -m "26.12.1"
git push --follow-tags
```

## Inspiration

Configs and guides this repo learned from: [docs/inspiration.md](docs/inspiration.md).

## License

MIT, see [LICENSE](LICENSE).
