{ pkgs, ... }:

let
  dexUid = 1000;
  raiUid = 1002;
in
{
  # Parolalarin ve yerel kullanici durumunun disktan okunmasina izin verir.
  users.mutableUsers = true;

  # Iki kullanici icin ayri birincil gruplar tanimlanarak dosya izolasyonu saglanir.
  users.groups.dex = {
    gid = dexUid;
  };
  users.groups.rai = {
    gid = raiUid;
  };

  # Ana yonetici kullanici: sistem yonetimi, rebuild/switch ve nihai karar mekanizmasi.
  users.users.dex = {
    isNormalUser = true;
    uid = dexUid;
    group = "dex";
    description = "Main administrator user";
    homeMode = "0700";
    extraGroups = [
      "networkmanager"
      "wheel"
      # Tek yonlu salt-okunur dosya erisimi: dex, sudo/chown olmadan kendi araclariyla
      # (yazi, Flatpak PDF/video oynaticilar) /home/rai altindaki dosyalari dogrudan
      # gorup acabilir ve rai-take ile kendi dizinine alabilir. rai ise /home/dex'i goremez.
      # dex -> rai aktarimi: rai-give ile /srv/exchange (system/modules/exchange.nix).
      "rai"
    ];
    shell = pkgs.fish;
    packages = [
      # dex terminalinden rai oturumuna user-1002.slice cgroup limitleri korunarak gecis.
      # (-i bayragi systemd v258+ ile --via-shell --chdir='~' kisayoludur.)
      (pkgs.writeShellScriptBin "rai-shell" ''
        exec ${pkgs.systemd}/bin/run0 --user=rai --slice=user-${toString raiUid}.slice -i "$@"
      '')
    ];
  };

  # Izole AI calisma kullanicisi: wheel yetkisi yok; AI ajanlari jail-nix.nix icinde sandbox'lanir.
  # uid degeri network.nix (rai-egress) ve system/modules/fish.nix tarafindan referans alinir.
  users.users.rai = {
    isNormalUser = true;
    uid = raiUid;
    group = "rai";
    description = "Isolated AI workspace user";
    # 0750: rai tam yetkili (rwx), rai grubu (yalnizca dex) salt-okunur/gecis (r-x), digerleri kapali.
    homeMode = "0750";
    extraGroups = [
      # YouTube video render islemlerinde GPU donanim hizlandirma icin.
      # system/modules/jail-nix.nix icinde yalnizca /home/rai/YouTube profiline baglanir.
      "render"
    ];
    shell = pkgs.fish;
    packages = with pkgs; [
      git
      ripgrep
      fd
      helix
      jq
      tree
      # Bu paketler rai'nin kendi kabugu icindir; jail'e aktarilmaz (ajan araclari
      # jail-nix.nix -> agentTools). Sandbox'li claude ve agy komutlari bu listeye
      # jail-nix.nix tarafindan eklenir.
    ];
  };

  # 1) rai kaynak koruma siniri: ajanlari ve render'i yavaslatmamak icin yalnizca
  # dex ve sistem cekirdegi icin minimum pay (%10-15 RAM) ayrilir.
  # CPUWeight bos sistemde hiz kisiti uygulamaz; yalnizca dex ile cakisma aninda dex'e oncelik verir.
  systemd.slices."user-${toString raiUid}" = {
    overrideStrategy = "asDropin";
    sliceConfig = {
      MemoryHigh = "85%";
      MemoryMax = "90%";
      TasksMax = 4096;
      CPUWeight = 50;
    };
  };

  # 2) rai gecici dosyalarini RAM'deki /tmp yerine diske alma (3 gun sonra temizlenir).
  # .cache dizini 0700 tutularak gecici/onbellek dosyalari dex'e dahi acilmaz.
  systemd.tmpfiles.rules = [
    "d /home/rai/.cache 0700 rai rai -"
    "d /home/rai/.cache/tmp 0700 rai rai 3d"
  ];

  # POSIX kabuklari (/etc/profile) icin rai TMPDIR ve umask 0027 ayari.
  # (Fish kabugu ayarlari system/modules/fish.nix icinde merkezi olarak yonetilir.)
  environment.extraInit = ''
    if [ "$(id -u)" -eq ${toString raiUid} ]; then
      export TMPDIR="$HOME/.cache/tmp"
      umask 0027
    fi
  '';
}
