{ lib, pkgs, ... }:
{
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;

    tmp.useTmpfs = true;

    # kexec syscall'u protectKernelImage ile kapali; bu yalnizca kexec-tools'u kaldirir.
    kexec.enable = false;

    # NTFS imaji cekirdekte degil, yetkisiz FUSE surecinde ayristirilir.
    supportedFilesystems.ntfs-3g = true;

    consoleLogLevel = 3;

    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 4;

        editor = false;
      };
      efi.canTouchEfiVariables = true;
      timeout = 4;
    };

    # lockKernelModules default.target'tan sonra modul yuklemeyi kapatir;
    # sonradan istenecek moduller burada onceden yuklenir.
    kernelModules = [
      "usb_storage"
      "uas"
      "sd_mod"

      "exfat"
      "fuse"

      "af_packet"
      "nf_log_syslog"

      # mac80211 sifreleri: CCMP (ccm), GCMP (gcm), PMF/WPA3 (cmac)
      "aes"
      "ctr"
      "ccm"
      "gcm"
      "cmac"
    ];

    blacklistedKernelModules = [
      "dccp"
      "sctp"
      "rds"
      "tipc"

      "firewire-core"
      "thunderbolt"
      "floppy"
      "bluetooth"
      "btusb"

      "sr_mod"
      "cdrom"

      "kvm"
      "kvm-intel"

      "msr"
      "joydev"
    ];

    kernelParams = [
      "quiet"
      "udev.log_priority=3"

      "init_on_alloc=1"
      "slab_nomerge"
      "page_alloc.shuffle=1"
      "randomize_kstack_offset=on"

      "intel_iommu=on"
      "iommu.strict=1"
      "iommu.passthrough=0"

      "efi=disable_early_pci_dma"

      "vsyscall=none"
      "debugfs=off"

      "ipv6.disable=1"

      # 32-bit syscall ABI'si kapali: 32-bit/multiarch uygulamalar (Steam, Wine) calismaz.
      "ia32_emulation=0"
    ];

    kernel.sysctl = {
      "kernel.kptr_restrict" = 2;
      "kernel.dmesg_restrict" = 1;
      "kernel.sysrq" = 0;

      "kernel.yama.ptrace_scope" = 2;

      "kernel.unprivileged_bpf_disabled" = 1;
      "net.core.bpf_jit_harden" = 2;

      "kernel.io_uring_disabled" = 2;
      # Mainline Linux cekirdeginde standart en siki seviye 2'dir (3 yalnizca Debian/linux-hardened yamasina ozgudur).
      "kernel.perf_event_paranoid" = 2;
      "vm.unprivileged_userfaultfd" = 0;

      # jail.nix (Bubblewrap) icin user namespace destegi acik tutulur.
      "user.max_user_namespaces" = 500;

      "fs.protected_fifos" = 2;
      "fs.protected_regular" = 2;
      "fs.protected_hardlinks" = 1;
      "fs.protected_symlinks" = 1;
      "fs.suid_dumpable" = 0;

      "dev.tty.ldisc_autoload" = 0;

      # TIOCSTI ile terminale tus enjeksiyonu kapali; jail-nix.nix'teki no-new-session bunu varsayar.
      "dev.tty.legacy_tiocsti" = 0;

      # ipv6.disable=1 altinda /proc/sys/net/ipv6 yoktur; parametreyle birlikte kaldirilmali.
      "net.ipv6.conf.all.disable_ipv6" = lib.mkForce null;
      "net.ipv6.conf.default.disable_ipv6" = lib.mkForce null;
      "net.ipv6.conf.default.use_tempaddr" = lib.mkForce null;
    };

    extraModprobeConfig = ''
      install dccp ${pkgs.coreutils}/bin/false
      install sctp ${pkgs.coreutils}/bin/false
      install rds ${pkgs.coreutils}/bin/false
      install tipc ${pkgs.coreutils}/bin/false

      # blacklist acik modprobe cagrisini engellemez (orn. uretilen
      # hardware-configuration.nix'teki boot.kernelModules = [ "kvm-intel" ]).
      install msr ${pkgs.coreutils}/bin/false
      install kvm ${pkgs.coreutils}/bin/false
      install kvm_intel ${pkgs.coreutils}/bin/false

      options iwlmvm power_scheme=1
    '';
  };

  security.protectKernelImage = true;
  security.lockKernelModules = true;

  systemd.coredump.enable = false;
  systemd.settings.Manager.DefaultLimitCORE = "0:0";
}
