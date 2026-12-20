{ config, ... }:

let
  inherit (config.lib.formats.rasi) mkLiteral;

  c = {
    bg = "#1c1c1c";
    sel = "#2e2e2e";
    border = "#2a2a2a";
    fg = "#9a9a9a";
    fgSel = "#e0e0e0";
    accent = "#c8c8c8";
  };
in
{
  programs.rofi = {
    enable = true;

    settings = {
      font = "Inter 11";
      terminal = "foot";
      # 2 = top
      location = 2;

      # Yalnizca drun; script, ssh, window ve filebrowser modlari yuklenmez.
      modes = [ "drun" ];

      # Uygulama ve giris gecmisi (rofi3.druncache, rofi-entry-history.txt) diske yazilmaz.
      disable-history = true;
      drun-display-format = "{name}";
      matching = "fuzzy";
      sort = true;
    };

    # Varsayilan tema iceri alinmaz; listview/message'daki kesikli kenarliklar gelmez.
    theme = {
      "*" = {
        background-color = mkLiteral "transparent";
        text-color = mkLiteral c.fg;
        border-color = mkLiteral c.border;
      };

      window = {
        width = mkLiteral "100%";
        background-color = mkLiteral c.bg;
        border = mkLiteral "0 0 1px 0 solid";
        padding = mkLiteral "8px 12px";
        children = map mkLiteral [ "horibox" ];
      };

      horibox = {
        orientation = mkLiteral "horizontal";
        spacing = mkLiteral "12px";
        children = map mkLiteral [
          "entry"
          "listview"
        ];
      };

      # Gizli; yazilan metin filtrelemeye devam eder.
      entry.enabled = false;

      listview = {
        layout = mkLiteral "horizontal";
        spacing = mkLiteral "4px";
        lines = 100;
        scrollbar = false;
      };

      element = {
        padding = mkLiteral "2px 8px";
        border-radius = mkLiteral "3px";
      };

      "element selected" = {
        background-color = mkLiteral c.sel;
        text-color = mkLiteral c.fgSel;
      };

      element-text = {
        text-color = mkLiteral "inherit";
        highlight = mkLiteral "bold ${c.accent}";
      };
    };
  };
}
