# mynixos

Personal NixOS + Home Manager flake. Two hosts (`home`, `work`), two users
(`ovo@home`, `antiroot@work`), Hyprland 0.56+ (Lua config era) with Noctalia,
Stylix theming, and nvf (Neovim).

## Layout

```
flake.nix            inputs + outputs (nixosConfigurations, homeConfigurations,
                     overlays, nixosModules, homeManagerModules, packages)
cachix.nix/          cachix substituters
hosts/
  home/              home host: default.nix (modules), hardware-configuration.nix,
                     disko-config.nix, nvidia.nix, printer.nix
  work/              work host: default.nix, hardware-configuration.nix
modules/
  nixos/             reusable NixOS feature modules + default.nix aggregator
                     (base, hyprland, greetd, plymouth, openrgb, waydroid, vm,
                      podman, kodi, iperf3, printing, nix-ld, gaming, fonts,
                      hypervisor, gpu-unlock, theme, containers/)
  home-manager/      reusable Home Manager modules + default.nix aggregator
                     (hyprland/, nvf/, shell/, rofi/, scripts/, theme.nix,
                      mpd, nemo, ranger, hypridle, quickshell_noctalia)
  theme.nix          shared Stylix base (imported by both nixos and hm sides)
users/               per-user home configs (ovo.nix, antiroot.nix) +
                     base.nix shared base imported by both
apps/graphical/      firefox + zen browser configs (user-local scripts/icons)
pkgs/                custom packages (gpu-unlock, cpuid-fault-emulation, ...)
overlays/            flake overlays (additions, modifications)
docs/                design specs (superpowers/specs/)
```

## Build / deploy

```sh
# system
sudo nixos-rebuild switch --flake .#home
sudo nixos-rebuild switch --flake .#work

# home (no root)
home-manager switch --flake .#ovo@home
home-manager switch --flake .#antiroot@work
# or via nh: NH_FLAKE is set to /etc/nixos on both hosts
```

Verify all four configs evaluate after module changes:

```sh
nixos-rebuild dry-build --flake .#home
nixos-rebuild dry-build --flake .#work
home-manager build --flake .#ovo@home
home-manager build --flake .#antiroot@work
```

## Hyprland notes

- The Hyprland config is the **Lua era** (0.56+): home-manager renders
  `wayland.windowManager.hyprland.settings` into `~/.config/hypr/hyprland.lua`.
  `modules/home-manager/hyprland/` holds the modules; `default.nix` import order
  matters because home-manager merges `extraConfig`/list settings in **reverse
  import order** (rules.nix is imported before noctalia.nix so Noctalia's window
  rule renders first).
- Autostart uses the `hyprland.start` Lua hook (`startups.nix`), not the old
  hyprlang `exec_cmd` list.
- Legacy `windowrule`/`layerrule` string lists are silently dropped in the Lua
  era; rules live as `hl.window_rule`/`hl.layer_rule` tables in `rules.nix`.
- Noctalia v5: lock is `noctalia msg session lock` (PAM `login` service),
  greeter is `noctalia-greeter` (`modules/nixos/greetd.nix`), IPC binds are in
  `hyprland/noctalia.nix`.
- Generated config is the source of truth: read `~/.config/hypr/hyprland.lua`
  (store symlink) after any change; syntax-check with `luac -p`.

## Conventions

- Git commits use gitmoji prefixes (`:sparkles:` feature, `:bug:` fix,
  `:wrench:` tweak, `:recycle:` refactor, `:arrow_up:` input update, `:memo:`
  docs).
- Format Nix with `alejandra` (`nix fmt`).
- Flakes evaluate the **git tree**: `git add` new/changed files before
  `nix build`, or the build sees the last commit.
- No version bumps inside refactors; keep generated outputs byte-identical when
  a change is meant to be semantics-preserving (diff the built configs).
