# Add your reusable NixOS modules to this directory, on their own file (https://nixos.wiki/wiki/Module).
# These should be stuff you would like to share with others, not your personal configurations.
{inputs, ...}: {
  # List your module files here
  # my-module = import ./my-module.nix;
  imports = [
    # inputs.nix-flatpak.nixosModules.nix-flatpak
    inputs.stylix.nixosModules.stylix
    inputs.disko.nixosModules.disko
    # inputs.hyprland.nixosModules.default
    # inputs.aic8800.nixosModules.default
    ./fonts.nix
    ./theme.nix
    ./gaming.nix
    # ./hypervisor.nix
    # ./gpu-unlock.nix
    # ./ollama.nix
    # ./open-webui.nix
    # ./privacy.nix
  ];
}
