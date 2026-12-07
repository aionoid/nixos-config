# Window and layer rules (Hyprland 0.56 Lua API).
#
# Folded from the former modules/home-manager/hyprland.nix (2026-12-07).
{...}: {
  wayland.windowManager.hyprland.settings = {
    # #-- Blurring Noctalia Layer Surfaces ---------------------------
    # Modern Lua API: hl.layer_rule({ match = { namespace = ... }, ... })
    # (replaces the legacy hyprlang `layerrule` string list, which the
    # 0.56 hl.config walker silently drops).
    # Noctalia docs "Blur" section: blur the bar/panels/dock/notifications,
    # and disable Hyprland's own layer animations for those surfaces so they
    # don't fight Noctalia's own animations.
    layer_rule = [
      {
        name = "noctalia";
        match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";
        no_anim = true;
        ignore_alpha = 0.5;
        blur = true;
        blur_popups = true;
      }
    ];

    # #-- Window Rules -----------------------------------------------
    # Modern Lua API: hl.window_rule({ match = { class/title = ... }, ... })
    # (replaces the legacy hyprlang `windowrule` string list).
    # NOTE: 0.56 matches with RE2 FullMatch (legacy used partial match), so
    # patterns are anchored with .* to preserve the old behaviour.
    window_rule = [
      {
        match.class = ".*foot-float.*";
        float = true;
      }
      {
        match.class = ".*kitty-float.*";
        float = true;
      }
      {
        match.class = ".*(yad|nm-connection-editor|pavucontrolk).*";
        float = true;
      }
      {
        match.class = ".*(xfce-polkit|kvantummanager|qt5ct).*";
        float = true;
      }
      {
        match.class = ".*(feh|Viewnior|Gpicview|Gimp|MPlayer).*";
        float = true;
      }
      {
        match.class = ".*(VirtualBox Manager|qemu|Qemu-system-x86_64).*";
        float = true;
      }
      {
        match.title = ".*File Operation Progress.*";
        float = true;
      }
      {
        match.title = ".*Confirm to replace files.*";
        float = true;
      }
      {
        match.class = ".*Waydroid.*";
        float = true;
      }
      {
        match.class = ".*com\\.jaoushingan\\.WaydroidHelper.*";
        float = true;
      }
      {
        match.class = ".*Waydroid.*";
        size = [
          1280
          720
        ];
      }
      # "workspace 5, match:title .*Private.*"
      {
        match.class = ".*Waydroid.*";
        workspace = "4";
      }
      {
        match.class = ".*com\\.jaoushingan\\.WaydroidHelper.*";
        workspace = "4";
      }
      {
        match.class = ".*zen-beta.*";
        workspace = "2";
      }
      {
        match.class = ".*zen-beta.*";
        opacity = "1.0 override 0.85 override 0.95 override";
      }
      {
        match.class = ".*Viewnior.*";
        size = [
          "monitor_w * 0.60"
          "monitor_h * 0.64"
        ];
      }
      {
        match.class = ".*Viewnior.*";
        center = true;
      }
      {
        match.class = ".*foot-full.*";
        animation = "slide down";
      }
      {
        match.class = ".*kitty-full.*";
        animation = "slide down";
      }
      {
        match.class = ".*wlogout.*";
        animation = "slide up";
      }
    ];
  };
}
