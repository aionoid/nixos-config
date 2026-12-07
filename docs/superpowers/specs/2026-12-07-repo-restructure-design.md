# Repo restructure design — 2026-12-07

## Intent

The mynixos flake accumulated drift over years of config evolution: dead modules
from superseded setups (nixvim→nvf, hyprlock→Noctalia lock, waybar/mako→Noctalia,
sddm→noctalia-greeter), feature modules loose in the `hosts/` root, and two
confusingly-named home-manager trees (root `home-manager/` = per-user configs vs
`modules/home-manager/` = reusable modules). Goal: every file has an obvious
home, dead code is gone (git history keeps it recoverable), and all four
buildable configs keep working.

## Approved decisions (user, via clarify)

- **Delete it all** — dead/dormant code is removed, not archived; git history recovers it.
- **Full restructure** — shared host modules → `modules/nixos/`, root `home-manager/` → `users/`, fold HM `hyprland.nix` into `hyprland/`.

## Target layout

```
mynixos/
├── flake.nix / flake.lock / cachix.nix / cachix/
├── hosts/
│   ├── home/   (default, hardware-configuration, nvidia, disko-config, printer)
│   └── work/   (default, hardware-configuration)
├── modules/
│   ├── nixos/          default.nix (aggregator) + base.nix (was hosts/global.nix)
│   │                   + hyprland, greetd, plymouth, openrgb, waydroid, vm, podman,
│   │                   kodi, iperf3, printing, nix-ld, containers/, fonts, theme,
│   │                   gaming, hypervisor, gpu-unlock
│   ├── home-manager/   default.nix + theme.nix + hyprland/ (core, rules, input,
│   │                   general, workspace, apps, startups, plugins, noctalia)
│   │                   + nvf/ shell/ rofi/ scripts/ + mpd, nemo, ranger, hypridle,
│   │                   quickshell_noctalia
│   └── theme.nix       (shared Stylix base, imported by both sides)
├── users/              (was home-manager/: ovo.nix, antiroot.nix, base.nix)
├── apps/graphical/     (firefox, zen)
├── overlays/  pkgs/
└── README.md
```

## Deletions (stage 1)

`nixos/` (pre-flake scaffold), `modules/home-manager/nixvim/` (39 files, superseded
by nvf), `andoird_dev.nix` (stray embedded flake + typo), `apps/cmd/`,
`apps/graphical/librewolf/` (import commented out, package not installed),
`hosts/{gnome,xfce,sddm,obs,office,llama-cpp,samba,x11keyboard}.nix`,
`modules/home-manager/{hyprlock,mako,waybar,wpaperd,quickshell_caelestia,quickshell_dms}.nix`,
`modules/nixos/{ollama,open-webui,privacy}.nix`, `nvf/{codecompanion,avante,mcphub}.nix`
(commented-out imports), `shell/zen.toml` + oh-my-posh toggle,
`scripts/{battery,brightness,changeWallpaper}.sh` (unreferenced),
`cachix/cuda-maintainers.nix.bak`, `cachix/llama-cpp.nix` (orphaned substituter).

Flake inputs removed (stage 5): `nixpkgs-unstable`, `nixpkgs-containers`, `nixvim`,
`hyprsplit`, `flake-utils` + all commented-out input blocks. `hyprland-plugins`
kept (documented extension point in hyprland/plugins.nix).

## Moves / renames

- Stage 2: `hosts/{global→base,hyprland,greetd,plymouth,openrgb,waydroid,vm,podman,kodi,iperf3,printing,nix-ld}.nix` + `hosts/containers/` → `modules/nixos/` (git mv; host import paths updated).
- Stage 3: `home-manager/` → `users/`; `home.nix` → `base.nix` (flake.nix + user imports updated).
- Stage 4: `modules/home-manager/hyprland.nix` folded into `hyprland/core.nix` (enable + xdg.portal/autostart + misc/dwindle/master) and `hyprland/rules.nix` (window_rule + layer_rule); `hyprland/inputs.nix` → `input.nix`.

## Cleanup (stage 6)

antiroot.nix duplicate `home` attrsets merged; ovo.nix commented monitor variants
removed; users/base.nix sessionPath dedupe + dead comment blocks removed;
base.nix NH_FLAKE dedupe + dead comment blocks removed; greetd regreet block,
kodi cage block, podman/vm/hypervisor/gaming/fonts dead comments removed;
hyprland/apps.nix dead waybar-themes bind removed (SUPER+SHIFT+T → missing script);
startups.nix dead autostart toggles removed.

## Kept intentionally

- `hosts/*/hardware-configuration.nix` (generated files, untouched).
- `hosts/containers/files/` + FIXME (explicit ini-generation TODO inside a live module) and its manual .py tools.
- Deprecation NOTE comments (special_scale_factor, smw C++ deprecation, hyprlock→Noctalia PAM note).
- `background_swap` / `cheatsheet` binds in hyprland/apps.nix (reference user-local scripts that may exist on the work machine; only the waybar bind is removed since waybar itself is deleted).

## Verification

Baselines captured before any edit (in `~/.hermes/cache/scratch/`):

| config | baseline drv |
|---|---|
| nixosConfigurations.home toplevel | `2x2gp11y5...-nixos-system-home-27.05.20261201.c555305.drv` |
| nixosConfigurations.work toplevel | `vxg9zpbr...-nixos-system-work-27.05.20261201.c555305.drv` |
| ovo@home activationPackage | `jk30lgkl...-home-manager-generation.drv` |
| antiroot@work activationPackage | `9955bvsnc...-home-manager-generation.drv` |

- Generated `hyprland.lua` saved: ovo 494 lines, antiroot 482 lines.
- Stages 1–4 must leave NixOS toplevel drvPaths identical except documented deltas (stage 1: llama-cpp substituter leaves nix.conf).
- After stage 4 both hyprland.lua files must be **byte-identical** to baseline (the fold is semantics-preserving; home-manager merges list/extraConfig definitions in reverse import order, so the window_rule noctalia-before-parent order is preserved by importing rules.nix immediately *before* noctalia.nix — verified empirically, both lua files byte-identical).
- After stage 6: lua diff = exactly the removed waybar bind; drv deltas explained by sessionPath/NH_FLAKE dedupe.
- Final: build all four configs, `luac -p` both luas, duplicate-bind check, `nix flake check`, alejandra format pass (separate commit), skill + .hermes.md layout update.

## Commit plan (gitmoji per .hermes.md)

1. `:recycle:` remove dead code and superseded modules
2. `:recycle:` move shared host feature modules into modules/nixos
3. `:truck:` rename home-manager/ to users/
4. `:recycle:` fold hyprland.nix into hyprland submodules
5. `:recycle:` prune flake inputs and outputs
6. `:wrench:` cleanup pass (dedupe, dead comments, dead bind)
7. `:memo:` README + .hermes.md layout update
8. `:wrench:` format with alejandra

## Non-goals

- No nixpkgs/input version updates, no behavior changes beyond the documented deltas,
  hardware-configuration files untouched, no printer-config unification (two real
  printers on two hosts).
