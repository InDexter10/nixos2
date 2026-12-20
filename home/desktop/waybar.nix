{ pkgs, ... }:

let
  # Renkler: terminal/foot.nix colors-dark.
  p = {
    bg = "#141513";
    surface = "#1c1e1d";
    hover = "#2a2d2f";
    border = "#31353c";
    fg = "#76797a";
    accent = "#4a9aa6";
    warn = "#f69c3c";
    urgent = "#ff4000";

    fontUI = "Inter";
    fontIcon = "Symbols Nerd Font";
    fontUISize = 10;
  };
in
{
  home.packages = [ pkgs.pavucontrol ];

  programs.waybar = {
    enable = true;

    systemd.enable = true;

    settings.main = {
      layer = "top";
      position = "bottom";
      height = 34;
      spacing = 2;

      modules-left = [
        "ext/workspaces"
        "wlr/taskbar"
      ];

      modules-right = [
        "wireplumber"
        "backlight"
        "privacy"
        "tray"
        "idle_inhibitor"
        "cpu"
        "memory"
        "network"
        "clock"
      ];

      "ext/workspaces" = {
        format = "{name}";
        sort-by-id = true;
        all-outputs = true;
        on-click = "activate";
        tooltip = false;
      };

      "wlr/taskbar" = {
        format = "{icon}";
        icon-size = 20;
        tooltip = false;
        sort-by-app-id = false;
        active-first = false;
        on-click = "minimize-raise";
        on-click-middle = "close";
        on-click-right = "maximize";
        all-outputs = false;
      };

      privacy = {
        icon-size = 16;
        icon-spacing = 6;
        transition-duration = 200;
        modules = [
          {
            type = "screenshare";
            tooltip = false;
          }
          {
            type = "audio-in";
            tooltip = false;
          }
        ];
      };

      tray = {
        icon-size = 16;
        spacing = 8;
        show-passive-items = false;
        tooltip = false;
      };

      idle_inhibitor = {
        format = "{icon}";
        format-icons = {
          activated = "󰈈";
          deactivated = "󰈉";
        };
        tooltip = false;
      };

      cpu = {
        interval = 3;
        format = "󰻠  {usage}%";
        states = {
          warning = 70;
          critical = 90;
        };
        on-click = "foot --title htop htop --sort-key PERCENT_CPU";
        tooltip = false;
      };

      memory = {
        interval = 5;
        format = "󰍛  {used:0.1f}G";
        tooltip = false;
        states = {
          warning = 75;
          critical = 90;
        };
        on-click = "foot --title htop htop --sort-key PERCENT_MEM";
      };

      wireplumber = {
        format = "{icon}  {volume}%";
        format-muted = "󰝟";
        format-icons = [
          "󰕿"
          "󰖀"
          "󰕾"
        ];
        max-volume = 100;
        scroll-step = 5;
        on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        on-click-right = "pavucontrol";
        tooltip = false;
      };

      backlight = {
        device = "intel_backlight";
        format = "{icon}  {percent}%";
        format-icons = [
          "󰃞"
          "󰃟"
          "󰃠"
        ];
        scroll-step = 5.0;
        min-brightness = 5.0;
        tooltip = false;
      };

      network = {
        interval = 5;
        format-wifi = "{icon}";
        format-ethernet = "󰈀";
        format-linked = "󰈀";
        format-disconnected = "󰤭";
        format-disabled = "󰤭";
        format-icons = [
          "󰤟"
          "󰤢"
          "󰤥"
          "󰤨"
        ];
        tooltip = false;
        on-click = "foot --title nmtui nmtui-connect";
        on-click-right = "foot --title nmtui nmtui";
      };

      clock = {
        interval = 30;
        format = "{:%d.%m.%Y  %H:%M}";
        # <tt>: takvim sutunlari yalnizca es-genislikli fontla hizalanir.
        tooltip-format = "<tt>{calendar}</tt>";
        calendar = {
          mode = "month";
          format = {
            months = "<span color='${p.fg}'><b>{}</b></span>";
            weekdays = "<span color='${p.fg}'>{}</span>";
            days = "<span color='${p.fg}'>{}</span>";
            today = "<span color='${p.accent}'><b><u>{}</u></b></span>";
          };
        };
      };
    };

    style = ''
      * {
        /* Ikinci sira YALNIZCA ikon kod noktalari icindir. */
        font-family: "${p.fontUI}", "${p.fontIcon}";
        font-size: ${toString p.fontUISize}pt;
        font-weight: 500;
        /* Sabit genislikli rakamlar: degerler degisince metin kaymaz. */
        font-feature-settings: "tnum";
        border: none;
        border-radius: 0;
        box-shadow: none;
        text-shadow: none;
        min-height: 0;
      }

      window#waybar {
        background-color: ${p.bg};
        color: ${p.fg};
        border-top: 1px solid ${p.border};
      }

      tooltip {
        background-color: ${p.surface};
        border: 1px solid ${p.border};
        border-radius: 6px;
      }
      tooltip label {
        color: ${p.fg};
        padding: 4px 6px;
      }

      #workspaces {
        margin-left: 6px;
      }
      #workspaces button {
        padding: 0 8px;
        margin: 5px 2px;
        color: ${p.fg};
        background-color: transparent;
        border-radius: 4px;
      }
      #workspaces button:hover {
        background-color: ${p.hover};
      }
      #workspaces button.active {
        background-color: ${p.hover};
        box-shadow: inset 0 -2px ${p.accent};
      }
      #workspaces button.urgent {
        color: ${p.urgent};
      }

      #taskbar {
        margin-left: 6px;
      }
      #taskbar button {
        padding: 0 8px;
        margin: 5px 2px;
        color: ${p.fg};
        background-color: transparent;
        border-radius: 4px;
        transition: background-color 150ms ease;
      }
      #taskbar button:hover {
        background-color: ${p.hover};
      }
      #taskbar button.active {
        background-color: ${p.hover};
        box-shadow: inset 0 -2px ${p.accent};
      }
      #taskbar button.minimized {
        opacity: 0.5;
      }
      #taskbar button.urgent {
        box-shadow: inset 0 -2px ${p.urgent};
      }

      #privacy,
      #tray,
      #idle_inhibitor,
      #cpu,
      #memory,
      #wireplumber,
      #backlight,
      #network,
      #clock {
        padding: 0 9px;
        margin: 5px 1px;
        color: ${p.fg};
        background-color: transparent;
        border-radius: 4px;
        transition: background-color 150ms ease;
      }

      /* Sabit genislik: min-width en genis icerige ("100%", "15.9G") gore secilir;
         icerik siniri asmadikca kutu boyutu degismez. */
      #cpu        { min-width: 64px; }
      #memory     { min-width: 72px; }
      #wireplumber{ min-width: 64px; }
      #backlight  { min-width: 64px; }
      #network    { min-width: 20px; }
      #clock      { min-width: 120px; margin-right: 6px; }

      #idle_inhibitor:hover,
      #cpu:hover,
      #memory:hover,
      #wireplumber:hover,
      #backlight:hover,
      #network:hover,
      #clock:hover {
        background-color: ${p.hover};
      }

      #cpu.warning,
      #memory.warning {
        color: ${p.warn};
      }
      #cpu.critical,
      #memory.critical {
        color: ${p.urgent};
      }

      #network.disconnected,
      #network.disabled {
        color: ${p.urgent};
      }

      #idle_inhibitor.activated {
        color: ${p.warn};
      }

      #privacy {
        color: ${p.urgent};
        padding: 0 6px;
      }

      /* GTK3'te ":empty" desteklenmez; waybar bos tepsiyi zaten gizler. */
      #tray > .needs-attention {
        background-color: ${p.urgent};
        border-radius: 4px;
      }
    '';
  };
}
