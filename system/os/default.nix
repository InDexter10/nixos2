{ ... }:

{
  imports = [
    ./boot.nix
    ./core-services.nix
    ./hardware-configuration.nix
    ./locale.nix
    ./network.nix
    ./nix.nix
    ./sudo-rs.nix
    ./users.nix
  ];

  system.stateVersion = "26.11";
}
