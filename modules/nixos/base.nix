{
  pkgs,
  inputs,
  ...
}: {
  imports = [
    ./nix-ld.nix
  ];
  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true;
  nix = {
    settings.experimental-features = ["nix-command" "flakes"];
    # dedupe identical store files before GC (btrfs reflinks make this cheap)
    autoOptimiseStore = true;
    # weekly GC, drop generations older than 2 weeks
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
    nixPath = ["nixpkgs=flake:nixpkgs"];
    registry.nixpkgs.flake = inputs.nixpkgs;
  };
  system.autoUpgrade.channel = "https://nixos.org/channels/nixpkgs-unstable";

  # use tailscale share on both WORK/HOME
  services.tailscale.enable = true;
  programs = {
    git.enable = true;
    direnv.enable = true;
    dconf.enable = true;
    zsh.enable = true;
  };

  # enable AppImage support
  programs.appimage = {
    enable = true;
    binfmt = true;
    package = pkgs.appimage-run.override {
      extraPkgs = pkgs:
        with pkgs; [
          gdk-pixbuf
          librsvg
          libgpg-error
        ];
    };
  };

  # Bootloader.
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernelPackages = pkgs.linuxKernel.packages.linux_xanmod_stable;
    binfmt.emulatedSystems = [
      "aarch64-linux"
      "i686-linux"
    ];
  };

  environment = {
    systemPackages = with pkgs; [
      androidenv.androidPkgs.platform-tools
      pciutils
      git
      kitty
      wget
      lsof
      mpv
      uv # python package manger in Rust
      gitmoji-cli
      home-manager
      #setting FLAKE=/etc/nixos/ config for nh
      nh
      usb-modeswitch
      # ntfs tools
      ntfs3g
      dosfstools
      ntfsprogs
      hfsprogs
      glycin-loaders
    ];
    sessionVariables = {
      NH_FLAKE = "/etc/nixos";
      XDG_CACHE_HOME = "$HOME/.cache";
      XDG_CONFIG_HOME = "$HOME/.config";
      XDG_DATA_HOME = "$HOME/.local/share";
      XDG_STATE_HOME = "$HOME/.local/state";
    };
  };

  # cap the journal (was ~3G on disk)
  environment.etc."systemd/journald.conf.d/size-limit.conf".text = ''
    [Journal]
    SystemMaxUse=200M
    SystemKeepFree=1G
  '';

  # Enable networking
  networking.networkmanager.enable = true;
  networking.networkmanager.plugins = with pkgs; [networkmanager-openvpn];

  # Set your time zone.
  time.timeZone = "Africa/Algiers";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };
  # Enable CUPS to print documents.
  services = {
    printing.enable = true;

    # Enable disks mount with Udisk
    udisks2.enable = true;

    # enable MTP devices
    gvfs.enable = true;

    # GPU Info/Controle/Monitor temp,fan,OC
    lact.enable = true;

    upower.enable = true;
    power-profiles-daemon.enable = true;
  };

  programs.gdk-pixbuf.modulePackages = [pkgs.librsvg];

  # Enable Gnome Disks
  programs.gnome-disks.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  security.polkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  systemd.targets.hibernate.enable = false;

  system.stateVersion = "24.11";
}
