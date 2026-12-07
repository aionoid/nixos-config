# Reusable NixOS modules, imported by every host (hosts/).
# Host-specific feature modules are imported directly by each host.
{inputs, ...}: {
  imports = [
    inputs.stylix.nixosModules.stylix
    inputs.disko.nixosModules.disko
    ./fonts.nix
    ./theme.nix
    ./gaming.nix
  ];
}
