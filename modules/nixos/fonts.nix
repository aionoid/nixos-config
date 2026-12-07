{pkgs, ...}: {
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-serif
    noto-fonts-lgc-plus
    noto-fonts-cjk-sans
    google-fonts
    icomoon-feather
    kacst
  ];
}
