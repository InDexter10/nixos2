{ pkgs, ... }:

let
  jsonFormat = pkgs.formats.json { };

  # /etc/claude-code/managed-settings.json icerigi (sistem garantili politika).
  # Root sahipliginde ve salt-okunur uretilir; kullanici (~/.claude/settings.json),
  # proje (.claude/settings.json) veya --settings parametresi bu kurallari ezemez.
  #
  # Sorumluluk siniri: Bu dosya yalnizca sandbox'in tek basina ayiramadigi uygulama
  # davranislarini (telemetri/guncelleme, kullanilmayan ozellikler, WebFetch/WebSearch,
  # calisma klasoru ici yikici komut onaylari) yonetir. Dosya sistemi ve ag sinirlari
  # jail-nix.nix ve network.nix tarafindan saglanir.
  #
  # allowManagedHooksOnly, allowManagedPermissionRulesOnly'yi de acar: kullanici/proje
  # izin kurallari ("bir daha sorma" dahil) yok sayilir, yalnizca buradaki kurallar gecerlidir.
  managedSettings = {
    # 1) Mahremiyet, telemetri, hata raporu, anket ve otomatik guncelleme kapatma.
    # Not: Kapali kaynak ikilide bunlar cekirdek garantisi degil, uygulama ici opt-out/hijyen ayaridir.
    env = {
      CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1";
      DISABLE_TELEMETRY = "1";
      DO_NOT_TRACK = "1";
      DISABLE_ERROR_REPORTING = "1";
      CLAUDE_CODE_ENABLE_TELEMETRY = "0";

      DISABLE_FEEDBACK_COMMAND = "1";
      CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY = "1";

      # NixOS'ta surum yonetimi yalnizca Nix uzerinden yapilir.
      DISABLE_UPDATES = "1";

      CLAUDE_CODE_ATTRIBUTION_HEADER = "0";
      CLAUDE_CODE_AUTO_CONNECT_IDE = "false";
    };

    # 2) Yerel veri saklama: 7 gunluk oturum gecmisi, proje hafizasi acik.
    cleanupPeriodDays = 7;
    autoMemoryEnabled = true;

    # Yerel git commit/PR mesajlarina Claude imzasi eklenmez.
    attribution = {
      commit = "";
      pr = "";
    };

    # 3) Kullanilmayan ve saldiri yuzeyi olusturan uygulama ozellikleri varsayilan kapali.
    disableAllHooks = true;
    allowManagedHooksOnly = true;

    allowManagedMcpServersOnly = true;
    allowAllClaudeAiMcps = false;
    allowedMcpServers = [ ];

    strictKnownMarketplaces = [ ];
    disableSideloadFlags = true;

    channelsEnabled = false;
    agentPushNotifEnabled = false;
    enableArtifact = false;

    # 4) Auto mode acildiginda tum kabuk komutlari siniflandiricidan gecer.
    autoMode = {
      classifyAllShell = true;
    };

    # 5) Yalnizca uygulama katmaninin ayirabildigi arac/onay kurallari.
    permissions = {
      # Her oturum Manual (default) onay modunda baslar.
      defaultMode = "default";

      # --dangerously-skip-permissions tamamen kapali.
      disableBypassPermissionsMode = "disable";

      # WebFetch kesin yasak (WebSearch acik ancak asagida zorunlu onaya tabi).
      deny = [
        "WebFetch"
      ];

      # Zorunlu insan onayi (Auto mode acikken dahi her seferinde kullaniciya sorar):
      # - WebSearch her aramada onay ister.
      # - Yazilabilir proje klasoru ($PWD) icinde yikici silme/git gecmis islemleri onay ister.
      ask = [
        "WebSearch"
        "Bash(rm *)"
        "Bash(git reset *)"
        "Bash(git clean *)"
        "Bash(git checkout -- *)"
        "Bash(git restore *)"
      ];
    };
  };
in
{
  # mode = "0644": /nix/store sembolik bagi yerine gercek root:root dosyasi uretir.
  # claude-code ikilisi sistem geneline kurulmaz; jail-nix.nix ile yalnizca rai'ye verilir.
  environment.etc."claude-code/managed-settings.json" = {
    source = jsonFormat.generate "claude-managed-settings.json" managedSettings;
    mode = "0644";
  };
}
