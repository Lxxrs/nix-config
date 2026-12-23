---
status: accepted
date: 2026-12-23
---

# Manage dotfiles with home-manager

## Context and Problem Statement

My dotfiles had their own repo and were linked with Stow. They drifted away from
this config: the OpenTofu completion still pointed to Homebrew after OpenTofu had
moved to Nix, and changes sat uncommitted on the Mac. I want the same dotfiles on
every machine I sit in front of.

## Considered Options

* Stow with its own repo, as before
* Stow inside this repo
* home-manager
* hjem or wrappers

## Decision Outcome

Chosen option: "home-manager", because one switch updates the system and the
dotfiles together, on macOS and NixOS. Stow inside this repo would still have to
be run by hand on every machine. hjem calls its macOS support experimental, and
configs in wrappers can't be edited quickly.

The original config file comes first. Nix options are for configs that differ per
machine or programs that need each other. Neovim is a live link, because I edit
it often and its plugin manager writes there. nixvim and nvf would mean rewriting
a Lua config that works.

### Consequences

* Good: every client gets the same config, and git shows when and why it changed.
* Good: the original files make it cheap to leave home-manager again.
* Bad: most changes need a switch.
* Bad: programs can't change their own config any more.
* Bad: one more input to keep up to date.

Look again if: hjem's macOS support is stable, or I move to the dendritic pattern.
