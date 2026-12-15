# This is your home-manager configuration file
{
  outputs,
  pkgs,
  config,
  ...
}: {
  imports = [
    ../apps/graphical
  ];

  nixpkgs = {
    overlays = [
      outputs.overlays.additions
      outputs.overlays.modifications
    ];
    config = {
      allowUnfree = true;
      allowUnfreePredicate = _: true;
    };
  };

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";
  xdg.userDirs.enable = true;

  home = {
    # Declarative equivalent of `home-manager switch -b backup`:
    # conflicting runtime files get moved to *.backup instead of
    # aborting the switch; overwriteBackup keeps repeat switches from
    # failing when a .backup file already exists.
    backupFileExtension = "backup";
    overwriteBackup = true;

    packages = with pkgs; [
      fastfetch
      cine
      qbittorrent
      gimp
      icomoon-feather
      alsa-utils
      usbutils
      gparted
      baobab
      lsof
      sysstat
      gedit
      qalculate-gtk
      pc
      uv # python package manger in Rust
      nodejs_latest # for npx and npm
      python3 # for zsh-autoswitch-virtualenv
      foliate
      # for testing
      chromium
      bleachbit
    ];

    shellAliases = {
      l = "lsd -l";
      t = "lsd --tree";
      cat = "bat";
      ta = "tmux attach";
      tn = "tmux new";
      ydl = "yt-dlp";
      nxc-stop = "sudo nixos-container stop";
      nxc-start = "sudo nixos-container start";
      nxc-login = "sudo nixos-container root-login";
      nxc-update = "sudo nixos-container update";
      n = "nvim .";
    };

    sessionVariables = {
      NIXOS_OZONE_WL = "1";

      EDITOR = "nvim";

      SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
      REQUESTS_CA_BUNDLE = "/etc/ssl/certs/ca-certificates.crt";
    };
  };
  # enable automount for new drives
  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;
  };

  # enable programs
  programs = {
    kitty.enable = true;
    bat.enable = true;
    lsd.enable = true;

    cava.enable = true;
    foot.enable = true;
    btop.enable = true;

    git = {
      enable = true;
      settings = {
        user.name = "Farouk Brown";
        user.email = "aionoid.xd@gmail.com";
      };
    };
  };

  home.sessionPath = [
    "${config.home.homeDirectory}/.local/bin"
  ];
  xsession.enable = true;
  xsession.numlock.enable = true;

  fonts.fontconfig.enable = true;

  home.stateVersion = "26.05";

  programs.home-manager.enable = true;
}
