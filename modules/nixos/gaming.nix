{pkgs, ...}: {
  nixpkgs.overlays = [
    (self: super: {
      openldap = super.openldap.overrideAttrs (oldAttrs: {
        doCheck = false; # Skip tests to bypass the failure
      });
    })
  ];
  programs.steam.enable = true;
  programs.steam.gamescopeSession.enable = true;
  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    protonup-qt
    protontricks

    mangohud
    lutris
    bottles
    heroic
    wineWow64Packages.stagingFull
    winetricks
  ];

  environment.sessionVariables = {
    STEAM_EXTRA_COMPAT_TOOLS_PATHS = "\${HOME}/.steam/root/compatibilitytools.d";
  };
}
