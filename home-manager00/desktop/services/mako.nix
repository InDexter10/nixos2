{ ... }:

{
  # Renkler: terminal/foot.nix colors-dark.
  services.mako = {
    enable = true;

    settings = {
      font = "Inter 10";
      background-color = "#141513";
      text-color = "#76797a";
      border-color = "#31353c";
      progress-color = "over #4a9aa6";
      border-size = 1;
      border-radius = 3;
      default-timeout = 5000;

      "urgency=critical" = {
        border-color = "#ff4000";
        default-timeout = 0;
      };
    };
  };
}
