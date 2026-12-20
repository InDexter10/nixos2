{ ... }:

{
  imports = [
    ./desktop/mime.nix
    ./desktop/others.nix
    ./desktop/rofi.nix
    ./desktop/swaylock.nix
    ./desktop/userdirs.nix
    ./desktop/waybar.nix

    ./desktop/services/mako.nix
    ./desktop/services/wlsunset.nix

    ./labwc

    ./packages/flatpakapps.nix
    ./packages/uyap.nix

    ./terminal/fish.nix
    ./terminal/foot.nix
    ./terminal/git.nix
    ./terminal/helix.nix
    ./terminal/yazi.nix
    ./terminal/others.nix

    ./home.packages.nix
  ];

  home.username = "dex00";
  home.homeDirectory = "/home/dex00";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;
}
