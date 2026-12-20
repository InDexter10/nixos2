{ ... }:
{
  nix = {
    channel.enable = false;

    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      # Yalnizca root guvenilir kullanicidir; rai sistemi degistiremez veya store'a keyfi ikili sokamaz.
      trusted-users = [ "root" ];

      # rai kabugu ve jail-nix.nix icindeki ajanlar tum proje klasorlerinde yerel flake,
      # build, develop ve check calistirabilir (daemon uzerinden, trusted olmadan).
      allowed-users = [
        "root"
        "dex"
        "rai"
      ];

      # Flake'lerdeki nixConfig (substituter vb.) kabul edilmez (varsayilan; acikca sabitlenir).
      accept-flake-config = false;

      warn-dirty = false;

      # Bos alan 10 GiB altina inerse 25 GiB olana kadar otomatik GC tetikler.
      min-free = 10 * 1024 * 1024 * 1024;
      max-free = 25 * 1024 * 1024 * 1024;
    };

    # gc (Pazartesi 00:00) ile lock ve disk I/O cakismasi olmamasi icin ayri zamana alinmistir.
    optimise = {
      automatic = true;
      dates = [ "Sun 03:30" ];
    };

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };

    # rai'nin tetikledigi build'ler nix-daemon.service altinda calisir (rai slice limitleri disinda);
    # build'ler masaustunu ve dex'i yavaslatmasin.
    daemonCPUSchedPolicy = "batch";
    daemonIOSchedClass = "idle";
  };

  systemd.services.nix-daemon = {
    environment.TMPDIR = "/var/tmp";

    serviceConfig = {
      # Build'lerin bellek baskisini sinirlar (sert limit degil; dex rebuild'lerini oldurmez).
      MemoryHigh = "80%";

      # DNS cozumlemesi icin yalnizca systemd-resolved stub adreslerine izin ver.
      IPAddressAllow = [
        "127.0.0.53/32"
        "127.0.0.54/32"
      ];

      # Localhost'un geri kalani ve tum yerel/ozel/rezerve ag bloklarini engelle.
      IPAddressDeny = [
        "0.0.0.0/8"
        "10.0.0.0/8"
        "100.64.0.0/10"
        "127.0.0.0/8"
        "169.254.0.0/16"
        "172.16.0.0/12"
        "192.0.0.0/24"
        "192.168.0.0/16"
        "198.18.0.0/15"
        "224.0.0.0/4"
        "240.0.0.0/4"
      ];
    };
  };
}
