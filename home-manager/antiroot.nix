{pkgs, ...}: {
  imports = [./home.nix];
  # username
  home = {
    username = "antiroot";
    homeDirectory = "/home/antiroot";
  };
  nixpkgs.config.permittedInsecurePackages = [
    # version must track the nixpkgs pin (7.3.7.1155 since the 2026-12 flake update)
    "googleearth-pro-7.3.7.1155"
  ];
  home = {
    packages = with pkgs; [
      onlyoffice-desktopeditors
      brasero
      # google earth and GIS
      qgis
      googleearth-pro
    ];
  };

  wayland.windowManager.hyprland = {
    settings = {
      # #-- Output -----------------------------------------------------
      monitor = ",preferred,auto,1";
      # HOME setup
      # monitor = [
      #   # :INFO: right monitor
      #   "HDMI-A-1,1600x900,1440x0,1.2"
      #   # :INFO: left monitor
      #   "DP-2,1440x900,0x0,1"
      #   # monitor = HDMI-A-1,1920x1080@60,1920x0,1
      #   ",preferred,auto,1"
      # ];
    };
  };
}
