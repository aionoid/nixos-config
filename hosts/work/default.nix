{
  pkgs,
  inputs,
  ...
}: {
  imports = [
    inputs.hardware.nixosModules.common-cpu-intel
    inputs.hardware.nixosModules.common-gpu-intel
    inputs.hardware.nixosModules.common-pc-ssd

    ./hardware-configuration.nix

    ../../modules/nixos/base.nix
    # desktop manager
    ../../modules/nixos/hyprland.nix
    # greeter
    ../../modules/nixos/greetd.nix
    ## boot theme
    ../../modules/nixos/plymouth.nix
    # containers
    ../../modules/nixos/containers
    # printers
    ../../modules/nixos/printing.nix
    ../../modules/nixos/vm.nix
    #waydroid
    #../../modules/nixos/waydroid.nix
    ../../modules/nixos/iperf3.nix
    ../../modules/nixos/podman.nix
  ];

  networking.hostName = "work";
  # set defaultUserShell for all users
  users.defaultUserShell = pkgs.zsh;
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.antiroot = {
    isNormalUser = true;
    description = "antiroot";
    extraGroups = ["networkmanager" "wheel" "audio" "adbusers" "users" "pipewire" "input" "ollama" "i2c" "lp" "lpadmin" "podman"];
    useDefaultShell = true;
    # packages = with pkgs; [ ];
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us,ara";
    options = "grp:lalt_lshift_toggle";
    variant = "";
  };
}
