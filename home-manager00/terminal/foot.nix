{ ... }:

{
  programs.foot = {
    enable = true;

    server.enable = false;

    settings = {
      main = {
        font = "JetBrains Mono:size=11, Symbols Nerd Font Mono:size=11";

        pad = "8x8";

        selection-target = "both";

        initial-color-theme = "dark";
      };

      security.osc52 = "disabled";

      scrollback = {
        lines = 5000;
        multiplier = "5.0";
      };

      cursor = {
        style = "block";
        blink = "yes";
      };

      # helix hex_steel_custom paleti, Claude Code dark-ansi rollerine gore.
      # Kod: bright5 keyword, bright6 type, bright4 literal, bright2 string,
      # bright3 fonksiyon, bright0 yorum, regular7 diger. regular1/2 diff arka plani.
      colors-dark = {
        background = "141513";
        foreground = "76797a";

        regular0 = "0e0e0d";
        regular1 = "591600";
        regular2 = "464a00";
        regular3 = "f69c3c";
        regular4 = "396884";
        regular5 = "f23672";
        regular6 = "6e8789";
        regular7 = "6d6666";

        bright0 = "31353c";
        bright1 = "ff4000";
        bright2 = "6e8789";
        bright3 = "c3c3bd";
        bright4 = "f78c5e";
        bright5 = "6e8789";
        bright6 = "9bc1bb";
        bright7 = "76797a";

        selection-foreground = "080a0b";
        selection-background = "4a9aa6";
        cursor = "0e0e0d d4d987";
        urls = "f78c5e";
      };

      mouse.hide-when-typing = "yes";

      bell.visual = "yes";

      "key-bindings" = {
        spawn-terminal = "Control+Shift+Return";

        pipe-selected = "[xargs -r -I{} foot hx {}] Control+Shift+e";
      };
    };
  };
}
