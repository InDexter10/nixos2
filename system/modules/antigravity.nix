{ pkgs, ... }:

let
  jsonFormat = pkgs.formats.json { };

  # PreToolUse hook betigi: search_web araci her cagrildiginda onbellekteki izinleri
  # yok sayarak (force_ask) kullanicidan acik onay ister.
  searchWebForceAskHook = pkgs.writeShellScript "agy-search-web-force-ask" ''
    printf '{"decision":"force_ask","reason":"Web aramasi icin kullanici onayi gerekli."}\n'
  '';

  # 1) /etc/antigravity/admin_settings.json (Resmi Linux MDM politikasi).
  # Antigravity (v1.5.30+) acilista dogrudan bu dosyayi okur (bireysel hesaplarda da gecerli).
  # Hata durumunda fail-closed davranir; yalnizca cekirdek MDM tavan kurallari tutulur.
  # Dogrulanan: agentControls.permissionPreset ("request_review"). Diger bolumlerin alan adlari
  # resmi dokumanda teyit edilemedi: ilk acilista agy giris/inference'i reddederse once bunlari kontrol et.
  adminSettings = {
    agentControls = {
      permissionPreset = "request_review";
    };

    browserControls = {
      browserEnabled = false;
    };

    mcpControls = {
      mcpEnabled = false;
    };

    pluginControls = {
      pluginsDisabled = true;
      marketplaceDisabled = true;
    };

    featureControls = {
      remoteControlEnabled = false;
      remoteAgentsEnabled = false;
      multiagentControls = {
        boostCommandDisabled = true;
        teamworkPreviewCommandDisabled = true;
      };
    };
  };

  # 2) /etc/antigravity/cli-settings.json (jail-nix.nix icinde agy --settings ile gecilecek oturum politikasi).
  # Sorumluluk siniri: calisma klasoru ($PWD) disinin gizlenmesi ve ag duvarlari
  # jail-nix.nix ve network.nix'tedir.
  # Burada yalnizca sandbox'in ayiramadigi uygulama davranislari ve $PWD ici yikici komut onaylari bulunur.
  cliSettings = {
    # "" = default modu (dosya duzenlemelerinde etkilesimli diff onayi ister).
    agentMode = "";

    toolPermission = "request-review";

    # Ic ice Bubblewrap cakismasini onlemek icin ic terminal sandbox'i kapali (asil izolasyon jail-nix.nix).
    enableTerminalSandbox = false;

    # Gereksiz ipucu, anket ve ek kredi kullanimini kapatir.
    # Not: Enable Telemetry Google hesabinda tutulur; ilk giriste /config -> Account altindan kapatilmalidir.
    showTips = false;
    showFeedbackSurvey = false;
    useG1Credits = false;

    permissions = {
      allow = [ ];

      # Yalnizca uygulama katmaninin ayirabildigi kesin yasaklar (WebFetch karsiligi ve MCP).
      deny = [
        "read_url(*)"
        "execute_url(*)"
        "mcp(*)"
      ];

      # Yazilabilir proje klasoru ($PWD) icinde yikici silme/git gecmis islemleri icin zorunlu onay.
      ask = [
        "command(rm)"
        "command(git reset)"
        "command(git clean)"
        "command(git checkout --)"
        "command(git restore)"
      ];
    };
  };

  # 3) /etc/antigravity/hooks.json (jail-nix.nix icinde ~/.gemini/config/hooks.json yoluna
  # salt-okunur baglanir). search_web araci icin her aramada zorunlu onay saglar.
  hooksConfig = {
    "search-web-approval" = {
      PreToolUse = [
        {
          matcher = "search_web";
          hooks = [
            {
              type = "command";
              command = "${searchWebForceAskHook}";
              timeout = 5;
            }
          ];
        }
      ];
    };
  };
in
{
  # mode = "0644": /nix/store sembolik bagi yerine gercek root:root dosyalari uretir.
  # antigravity-cli (agy) ikilisi sistem geneline kurulmaz; jail-nix.nix ile yalnizca rai'ye verilir.
  environment.etc = {
    "antigravity/admin_settings.json" = {
      source = jsonFormat.generate "antigravity-admin-settings.json" adminSettings;
      mode = "0644";
    };

    "antigravity/cli-settings.json" = {
      source = jsonFormat.generate "antigravity-cli-settings.json" cliSettings;
      mode = "0644";
    };

    "antigravity/hooks.json" = {
      source = jsonFormat.generate "antigravity-hooks.json" hooksConfig;
      mode = "0644";
    };
  };
}
