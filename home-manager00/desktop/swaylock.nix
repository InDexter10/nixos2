{ ... }:

{
  # PAM: programs.labwc (nixpkgs wayland-session.nix) security.pam.services.swaylock'u acar.
  # Renkler: terminal/foot.nix colors-dark.
  programs.swaylock = {
    enable = true;

    settings = {
      font = "Inter";
      ignore-empty-password = true;
      show-failed-attempts = true;

      color = "141513";
      line-uses-inside = true;
      separator-color = "00000000";

      inside-color = "141513";
      ring-color = "31353c";
      text-color = "76797a";
      key-hl-color = "4a9aa6";
      bs-hl-color = "f69c3c";

      inside-clear-color = "141513";
      ring-clear-color = "f69c3c";
      text-clear-color = "f69c3c";

      inside-ver-color = "141513";
      ring-ver-color = "9bc1bb";
      text-ver-color = "9bc1bb";

      inside-wrong-color = "141513";
      ring-wrong-color = "ff4000";
      text-wrong-color = "ff4000";
    };
  };
}
