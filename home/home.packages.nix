{ pkgs, ... }:

{
  home.packages = with pkgs; [

    wl-clipboard
    brightnessctl

    tree
    jq
    htop
    ripgrep
    pciutils
    usbutils
    binutils
    file
    unzip
    fd

  ];

}
