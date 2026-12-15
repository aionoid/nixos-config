{...}: {
  imports = [./base.nix];
  # username
  home = {
    username = "ovo";
    homeDirectory = "/home/ovo";

    # nh needs to know where the live flake is; /etc/nixos is a stale tree
    sessionVariables.NH_FLAKE = "/home/ovo/Documents/mynixos";
  };

  wayland.windowManager.hyprland = {
    settings = {
      # #-- Output -----------------------------------------------------
      monitor = [
        # :INFO: right monitor
        {
          output = "HDMI-A-1";
          mode = "1920x1080";
          position = "0x0";
          scale = 1;
        }
        # :INFO: left monitor
        {
          output = "DP-2";
          mode = "1440x900";
          position = "1920x0";
          transform = 1;
          scale = 1;
        }
      ];
    };
  };
}
