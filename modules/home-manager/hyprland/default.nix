# hyprland
#
# Ordering note: the generated hyprland.lua concatenates `extraConfig` and
# list settings (window_rule/layer_rule) in reverse of this import list
# (verified against the pre-fold baseline). ./rules.nix is therefore imported
# before ./noctalia.nix so Noctalia's window rule still renders first, and the
# extraConfig block order (noctalia -> apps -> workspace) is preserved.
{...}: {
  imports = [
    ./core.nix
    ./startups.nix
    ./plugins.nix
    ./general.nix
    ./input.nix
    ./workspace.nix
    ./apps.nix
    ./rules.nix
    ./noctalia.nix
  ];
}
