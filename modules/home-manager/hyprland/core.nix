# Core Hyprland wiring: enable the window manager, portals/autostart, and the
# base compositor settings (misc + layout engines).
#
# Folded from the former modules/home-manager/hyprland.nix (2026-12-07).
{pkgs, ...}: {
  xdg.autostart.enable = true;
  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
    config = {
      common = {
        default = ["hyprland" "gtk"];
      };
    };
  };

  wayland.windowManager.hyprland = {
    enable = true;

    settings = {
      # #-- Miscellaneous ----------------------------------------------
      config.misc = {
        disable_hyprland_logo = true;
        disable_splash_rendering = false;
        vrr = 1;
        mouse_move_enables_dpms = false;
        always_follow_on_dnd = true;
        layers_hog_keyboard_focus = true;
        animate_manual_resizes = false;
        disable_autoreload = false;
        enable_swallow = false;
        focus_on_activate = true;
        #swallow_regex =                ;
        #	no_direct_scanout = false      ;
      };

      # #-- Debug (Only for developers) --------------------------------
      # config.debug = {
      #   overlay = false;
      #   damage_blink = false;
      #   disable_logs = false;
      #   disable_time = true;
      #   damage_tracking = 2;
      # };

      # #-- Layout : Dwindle ------------------
      config.dwindle = {
        # pseudotile = false; #BUG: option removed ?
        force_split = 0;
        preserve_split = false;
        # NOTE: deprecated / no-op in Hyprland 0.56 (kept for reference)
        special_scale_factor = 0.8;
        split_width_multiplier = 1.0;
        use_active_for_splits = true;
      };
      # #-- Layout : Master --------------------------
      config.master = {
        # NOTE: deprecated / no-op in Hyprland 0.56 (kept for reference)
        special_scale_factor = 0.8;
        new_on_top = false;
        orientation = "left";
        # inherit_fullscreen = true; # REMOVED
      };

      # #-- Output -----------------------------------------------------
      # monitor = ,preferred,auto,1
      # Per-user monitor layouts live in users/ovo.nix / users/antiroot.nix.
      # HOME setup
      # config.monitor = [
      #   # :INFO: right monitor
      #   "HDMI-A-1,1600x900,1440x0,1.2"
      #   # :INFO: left monitor
      #   "DP-2,1440x900,0x0,1"
      #   # monitor = HDMI-A-1,1920x1080@60,1920x0,1
      #   ",preferred,auto,1"
      # ];

      # bindl = let
      #   lockscreen = "hyprlock";
      # in [
      #   ",switch:Lid Switch, exec, echo 'Lid Switch'"
      #   ",switch:on:Lid Switch, exec, ${lockscreen}"
      # ];
      # #
      # # #-- Mouse Buttons ----------------------------------------------
      # bindm = [
      #   "SUPER, mouse:272, movewindow"
      #   "SUPER, mouse:273, resizewindow"
      # ];
    };
  };
}
