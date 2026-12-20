{ config, lib, ... }:

let
  raiUid = toString config.users.users.rai.uid;
in
{
  programs.fish = {
    enable = true;

    # mkBefore: labwc.nix'teki "exec labwc"tan once calismali ki grafik oturum devralsin.
    # rai icin 0027 (dex'in salt-okunur dosya erisimi icin), dex ve diger kullanicilar icin 077 uygulanir.
    loginShellInit = lib.mkBefore ''
      if test (id -u) -eq ${raiUid}
        umask 0027
      else
        umask 077
      end
    '';

    # Tum fish oturumlarinda (login olmayan kabuklar dahil) rai icin disk tabanli TMPDIR ve umask 0027 garantisi.
    shellInit = ''
      if test (id -u) -eq ${raiUid}
        set -gx TMPDIR "$HOME/.cache/tmp"
        umask 0027
      end
    '';
  };
}
