{
  pkgs,
  inputs,
  ...
}: {
  imports = [
    inputs.hardware.nixosModules.common-cpu-amd
    inputs.hardware.nixosModules.common-pc-ssd

    ./hardware-configuration.nix
    ./nvidia.nix
    ./disko-config.nix
    ./printer.nix
    ../../modules/nixos/hypervisor.nix
    ../../modules/nixos/gpu-unlock.nix

    ../../modules/nixos/base.nix
    # desktop manager
    ../../modules/nixos/hyprland.nix
    # greeter
    ../../modules/nixos/greetd.nix
    ## boot theme
    ../../modules/nixos/plymouth.nix
    ## containers (not enabled on this host)
    # ../../modules/nixos/containers
    ## rgb controle
    ../../modules/nixos/openrgb.nix
    ../../modules/nixos/waydroid.nix
    ## VM
    ../../modules/nixos/vm.nix
    ../../modules/nixos/podman.nix
    # KODI
    ../../modules/nixos/kodi.nix
  ];
  networking.hostName = "home";
  # set defaultUserShell for all users
  users.defaultUserShell = pkgs.zsh;
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.ovo = {
    isNormalUser = true;
    description = "ovo";
    extraGroups = ["networkmanager" "wheel" "audio" "adbusers" "users" "pipewire" "input" "ollama" "i2c" "lp" "lpadmin" "podman" "docker"];
    useDefaultShell = true;
    # packages = with pkgs; [];
  };

  services.displayManager.noctalia-greeter = {
    settings = {
      output = {
        name = "HDMI-A-1;DP-2";
        transforms = "HDMI-A-1:normal;DP-2:90";
      };
    };
  };

  environment.sessionVariables = {
    AQ_DRM_DEVICES = "/var/card3070:/var/card3090";
    WLR_DRM_DEVICES = "/var/card3070:/var/card3090";
  };
}
