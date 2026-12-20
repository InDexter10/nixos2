{
  config,
  lib,
  pkgs,
  ...
}:

let
  files = [
    "rc.xml"
    "environment"
    "themerc-override"
  ];

  lock = "${lib.getExe config.programs.swaylock.package} -f";
  wlopm = lib.getExe pkgs.wlopm;
in
{
  wayland.windowManager.labwc = {
    enable = true;
    package = null; # paket sistemden: programs.labwc

    # 20 dk kilit, +1 dk ekran kapanir, +1 dk suspend.
    # Wayland idle-inhibit (Firefox/mpv video, waybar idle_inhibitor) sayaclari durdurur.
    # Ses calarken (ALSA PCM RUNNING) suspend atlanir; kilit ve ekran kapanmasi surer.
    autostart = [
      ''
        ${lib.getExe pkgs.swayidle} -w \
          timeout 1200 '${lock}' \
          timeout 1260 '${wlopm} --off "*"' resume '${wlopm} --on "*"' \
          timeout 1320 'grep -qs RUNNING /proc/asound/card*/pcm*p/sub*/status || systemctl suspend' \
          before-sleep '${lock}' \
          after-resume '${wlopm} --on "*"' \
          lock '${lock}' &
      ''
    ];
  };

  xdg.configFile = lib.listToAttrs (
    map (f: lib.nameValuePair "labwc/${f}" { source = ./${f}; }) files
  );
}
