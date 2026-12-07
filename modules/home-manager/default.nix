# Reusable home-manager modules, imported by every user config (users/).
{inputs, ...}: {
  imports = [
    inputs.stylix.homeModules.stylix
    inputs.nvf.homeModules.default
    inputs.zen-browser.homeModules.beta
    inputs.noctalia.homeModules.default
    ./nvf
    ./shell
    ./mpd.nix
    ./theme.nix
    ./scripts
    ./rofi
    ./nemo.nix
    ./hyprland.nix
    ./quickshell_noctalia.nix
    ./ranger.nix
    ./hypridle.nix
  ];
}
