{ config, pkgs, ... }:

let
  raiHome = config.users.users.rai.home;
  exchangeDir = "/srv/exchange";
  rsync = "${pkgs.rsync}/bin/rsync";

  # Ortak guvenli kopyalama bayraklari: symlink, cihaz ve ozel dosyalar (fifo, soket) atlanir.
  safeCopy = "-r --times --no-links --no-devices --no-specials";

  # dex -> rai: dosyalari /srv/exchange'e rai'nin okuyabilecegi izinlerle kopyalar.
  raiGive = pkgs.writeShellScriptBin "rai-give" ''
    set -euo pipefail
    if [ "$(id -un)" != "dex" ]; then
      echo "[HATA] rai-give yalnizca dex tarafindan calistirilabilir." >&2
      exit 1
    fi
    if [ "$#" -lt 1 ]; then
      echo "Kullanim: rai-give <dosya|dizin>..." >&2
      exit 1
    fi
    exec ${rsync} ${safeCopy} --chmod=D2750,F640 -- "$@" ${exchangeDir}/
  '';

  # rai -> dex: rai'nin ev dizininden dex'e kopyalar. Calistirma bitleri kaldirilir
  # (yanlislikla calistirma olmaz); kaynak gercek yolu ${raiHome} disina cikamaz.
  raiTake = pkgs.writeShellScriptBin "rai-take" ''
    set -euo pipefail
    if [ "$(id -un)" != "dex" ]; then
      echo "[HATA] rai-take yalnizca dex tarafindan calistirilabilir." >&2
      exit 1
    fi
    if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
      echo "Kullanim: rai-take <${raiHome} altindaki dosya|dizin> [hedef dizin, varsayilan ~/rai-import]" >&2
      exit 1
    fi
    src="$(realpath -e -- "$1")"
    case "$src" in
      ${raiHome}/*) ;;
      *)
        echo "[HATA] Kaynak ${raiHome} altinda olmali: $src" >&2
        exit 1
        ;;
    esac
    dest="''${2:-$HOME/rai-import}"
    mkdir -p -m 0700 -- "$dest"
    exec ${rsync} ${safeCopy} --chmod=D700,F600 -- "$src" "$dest"/
  '';
in
{
  # Takas modeli:
  # - dex -> rai: /srv/exchange (dex:rai 2750). Ust dizin root'a ait oldugu icin rai bu dizini
  #   silemez, degistiremez veya icine yazamaz; yalnizca okur. Ajanlar bu dizini gormez;
  #   dosyalari projeye rai kendi kabugundan kopyalar.
  # - rai -> dex: ayri yazma alani yok; dex /home/rai'yi grup izniyle okur ve rai-take ile
  #   symlink izlemeden, calistirma bitlerini kaldirarak kendi alanina alir.
  systemd.tmpfiles.rules = [
    "d ${exchangeDir} 2750 dex rai -"
    # dex baska bir yolla (dosya yoneticisi vb.) kopyalasa da rai okuyabilsin (dex umask'i 077).
    "a+ ${exchangeDir} - - - - group:rai:r-x,default:group:rai:r-x"
  ];

  users.users.dex.packages = [
    raiGive
    raiTake
  ];
}
