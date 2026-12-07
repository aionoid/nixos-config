{pkgs, ...}: {
  # Add inputstream-adaptive to your Kodi packages
  environment.systemPackages = with pkgs; [
    (kodi-wayland.withPackages (kodiPkgs:
      with kodiPkgs; [
        inputstream-adaptive
      ]))
  ];

  # Point Kodi/InputStream to the system's Widevine CDM library
  # home.file.widevine-lib.source = "${pkgs.unfree.widevine-cdm}/share/google/chrome/WidevineCdm/_platform_specific/linux_x64/libwidevinecdm.so";
}
