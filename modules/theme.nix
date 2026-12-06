{
  config,
  pkgs,
  ...
} @ inputs: {
  stylix.enable = true;
  # The Stylix input is built against NixOS/HM 26.11 while this flake tracks
  # newer nixpkgs; the release-mismatch warning is expected until Stylix ships
  # a matching release, so disable the check rather than pinning nixpkgs back.
  stylix.enableReleaseChecks = false;
  stylix.polarity = "dark";
  # stylix.image = "${pkgs.gnome-backgrounds}/share/backgrounds/gnome/morphogenesis-d.svg";
  stylix.image = null;
  # stylix.image = "${pkgs.gnome-backgrounds}/share/backgrounds/gnome/vnc-d.png";
  stylix.base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";
  # stylix.base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";
  # stylix.base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-material-dark-hard.yaml";

  stylix.opacity = {
    terminal = 1.0;
    popups = 0.8;
    desktop = 0.1;
    applications = 1.0;
  };

  stylix.cursor = {
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 32;
  };

  stylix.fonts = {
    sizes = {
      terminal = 11;
    };
    serif = {
      package = pkgs.dejavu_fonts;
      name = "DejaVu Serif";
    };

    sansSerif = {
      package = pkgs.dejavu_fonts;
      name = "DejaVu Sans";
    };

    monospace = {
      # package = pkgs.nerdfonts.override {fonts = ["Hermit"];};
      # name = "Hermit Nerd Font Mono";
      # package = pkgs.nerdfonts.override {fonts = ["JetBrainsMono"];};
      package = pkgs.nerd-fonts.jetbrains-mono; #INFO: on new version
      name = "JetBrainsMono Nerd Font Mono";
    };

    emoji = {
      package = pkgs.twitter-color-emoji;
      name = "Twitter Color Emoji";
    };
  };
}
