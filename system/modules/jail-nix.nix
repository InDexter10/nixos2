{
  config,
  lib,
  pkgs,
  jail-nix,
  ...
}:

let
  jail = jail-nix.lib.init pkgs;
  raiHome = config.users.users.rai.home;

  # jail.nix (7cd53ac) varsayilan taban izinleri her jail'e zaten eklenir:
  # - base: --proc /proc, --dev /dev, tmpfs /tmp, tmpfs ~ (HOME gecicidir), /bin/sh,
  #   --clearenv; LANG, HOME, TERM zorunlu aktarilir.
  # - bind-nix-store-runtime-closure, fake-passwd (/etc/passwd yalnizca root + rai).
  # - user/ipc/pid/net/uts/cgroup namespace'leri ayrilir, --die-with-parent aciktir.
  # Asagida yalnizca bunlarin uzerine eklenenler tanimlanir.

  # Ajanlarin jail icinde gorecegi araclarin tek kaynagi. Proje araclari (ffmpeg, derleyiciler vb.)
  # her projenin kendi flake.nix / devShell'inden `nix develop` ile gelir.
  # rai'nin kendi kabugundaki paketler (users.nix) jail'e aktarilmaz.
  agentTools = with pkgs; [
    bashInteractive
    coreutils
    diffutils
    findutils
    gawk
    gnugrep
    gnused
    gnutar
    gzip
    which

    git
    ripgrep
    fd
    jq
    tree
    helix

    config.nix.package
  ];

  # Ajan basina git kimligi. rai'de GitHub hesabi/SSH anahtari olmadigi icin uzak islemler
  # kimlik dogrulamada durur; yerel git islemlerinin tamami serbesttir.
  mkGitConfig =
    name:
    pkgs.writeText "${name}-gitconfig" ''
      [user]
        name = ${name} (rai)
        email = ${name}@rai.localhost
      [init]
        defaultBranch = main
      [commit]
        gpgsign = false
    '';

  # Tum ajanlarda ortak izolasyon tabani.
  commonCombinators = with jail.combinators; [
    # network: host ag namespace'i + /etc/hosts, nsswitch.conf, resolv.conf, /etc/ssl
    # (symlink zinciri izlenerek) ve time-zone. Disari cikis network.nix'teki rai-egress ile sinirli.
    network
    mount-cwd

    # --new-session (setsid) TUI'lerde pencere boyutu (SIGWINCH) ve /dev/tty'yi bozar. Korudugu
    # TIOCSTI enjeksiyonu cekirdekte kapalidir (boot.nix: dev.tty.legacy_tiocsti = 0).
    no-new-session

    (add-pkg-deps agentTools)

    # Tum store salt-okunur: nix develop/build ve proje bagimliliklari icin gerekli.
    # Store'da sir bulunmamalidir (herkes tarafindan okunabilir).
    (ro-bind "/nix/store" "/nix/store")

    # Proje betiklerindeki `#!/usr/bin/env ...` satirlari icin (/bin/sh base tarafindan baglanir).
    (ro-bind "${pkgs.coreutils}/bin/env" "/usr/bin/env")

    # Nix: tum proje klasorlerinde yerel flake, build, develop ve check.
    # Build'leri nix-daemon kendi sandbox'inda yapar; rai trusted-users icinde degildir.
    # /etc/static/nix, /etc/nix/nix.conf -> /etc/static/nix/nix.conf bagi icin gereklidir.
    (ro-bind "/etc/nix" "/etc/nix")
    (ro-bind "/etc/static/nix" "/etc/static/nix")
    (rw-bind "/nix/var/nix/daemon-socket" "/nix/var/nix/daemon-socket")
    (set-env "NIX_REMOTE" "daemon")

    # Ortam ve UTF-8 yerel ayari. set-env, base'in zorunlu LANG/TERM aktarimini ezer;
    # boylece degisken tanimsizsa jail hata vermez.
    (set-env "USER" "rai")
    (set-env "LANG" "en_US.UTF-8")
    (set-env "LC_ALL" "en_US.UTF-8")
    (set-env "LOCALE_ARCHIVE" "${pkgs.glibcLocales}/lib/locale/locale-archive")
    (set-env "TERM" (noescape "\"\${TERM:-xterm-256color}\""))
    (try-fwd-env "COLORTERM")
  ];

  # YouTube klasoru altinda otomatik eklenen donanim hizlandirma katmani.
  gpuCombinators = with jail.combinators; [
    gpu
  ];

  # Ajan basina kalici dizinler. Her ajan yalnizca kendi dizinlerini gorur; ~/.cache ajan basina
  # ayridir (nix eval/fetch onbellegi dahil), boylece ajanlar birbirinin onbellegine dokunamaz.
  # TMPDIR diskte tutulur (/tmp RAM'dedir) ve 3 gunde temizlenir.
  agentCache = name: "${raiHome}/.cache/agents/${name}";

  # 1) Claude Code
  claudeEntry = pkgs.writeShellScriptBin "claude-entry" ''
    umask 0027
    exec ${pkgs.unstable.claude-code}/bin/claude "$@"
  '';

  claudeCombinators =
    commonCombinators
    ++ (with jail.combinators; [
      # Sistem garantili managed-settings.json (claude.nix) salt-okunur.
      (ro-bind "/etc/claude-code" "/etc/claude-code")

      # CLAUDE_CONFIG_DIR ile .claude.json da dizin icinde tutulur (atomic-rename/EBUSY onlenir).
      (rw-bind "${raiHome}/.claude" "${raiHome}/.claude")
      (rw-bind (agentCache "claude") "${raiHome}/.cache")
      (set-env "CLAUDE_CONFIG_DIR" "${raiHome}/.claude")
      (set-env "TMPDIR" "${raiHome}/.cache/tmp")
      (set-env "GIT_CONFIG_GLOBAL" "${mkGitConfig "claude"}")
    ]);

  # 2) Antigravity CLI (agy)
  agyEntry = pkgs.writeShellScriptBin "agy-entry" ''
    umask 0027
    exec ${pkgs.unstable.antigravity-cli}/bin/agy \
      --settings /etc/antigravity/cli-settings.json \
      "$@"
  '';

  agyCombinators =
    commonCombinators
    ++ (with jail.combinators; [
      # Sistem garantili MDM, oturum politikasi ve hook dosyalari (antigravity.nix).
      (ro-bind "/etc/antigravity" "/etc/antigravity")

      # agy durum, log ve OAuth token yenilemesi icin ~/.gemini ve ~/.antigravity yazilabilir olmali.
      # Jail'de D-Bus/keyring yoktur; agy dosya tabanli kimlik deposuna duser.
      (rw-bind "${raiHome}/.gemini" "${raiHome}/.gemini")
      (rw-bind "${raiHome}/.antigravity" "${raiHome}/.antigravity")
      (rw-bind (agentCache "agy") "${raiHome}/.cache")

      # search_web force_ask hook'u, yazilabilir ~/.gemini uzerine salt-okunur baglanir
      # (agy global hook'u yalnizca bu yoldan okur).
      (ro-bind "/etc/antigravity/hooks.json" "${raiHome}/.gemini/config/hooks.json")

      (set-env "AGY_CLI_DISABLE_AUTO_UPDATE" "true")
      (set-env "TMPDIR" "${raiHome}/.cache/tmp")
      (set-env "GIT_CONFIG_GLOBAL" "${mkGitConfig "agy"}")
    ]);

  # Kalici dizinler: tmpfiles ve dispatcher ayni listeyi kullanir.
  persistentDirs = {
    claude = [
      "${raiHome}/.claude"
      (agentCache "claude")
    ];
    agy = [
      "${raiHome}/.gemini"
      "${raiHome}/.gemini/config"
      "${raiHome}/.antigravity"
      (agentCache "agy")
    ];
  };

  # Calisma dizinini denetleyen ve dogru jail'i secen yonlendirici:
  # - Yalnizca /home/rai/<Proje> ve alt dizinlerinde calisir; /home/rai koku, disi ve gizli
  #   dizinler reddedilir. Ajan yalnizca baslatildigi dizini ve altini gorur (mount-cwd).
  # - /home/rai/YouTube (ve alti) -> GPU acik; diger tum projeler -> GPU kapali.
  # - Nix tum projelerde aciktir.
  mkDispatcher =
    {
      name,
      basePkg,
      gpuPkg,
    }:
    let
      dirs = persistentDirs.${name};
    in
    pkgs.writeShellScriptBin name ''
      set -euo pipefail

      if [ "$(id -un)" != "rai" ]; then
        echo "[HATA] '${name}' yalnizca 'rai' kullanicisi olarak calistirilabilir." >&2
        exit 1
      fi

      cwd="$(pwd -P)"
      home_dir="${raiHome}"

      case "$cwd" in
        "$home_dir"/*)
          rel="''${cwd#"$home_dir"/}"
          first_seg="''${rel%%/*}"
          if [ -z "$first_seg" ] || [[ "$first_seg" == .* ]]; then
            echo "[HATA] Ajan gizli dizinlerde (${raiHome}/.*) calistirilamaz." >&2
            exit 1
          fi
          ;;
        *)
          echo "[HATA] Ajan yalnizca ${raiHome} altindaki bir proje klasorunde calistirilabilir." >&2
          exit 1
          ;;
      esac

      # mount-cwd $PWD'yi baglar; denetlenen fiziksel yol ile baglanan yol ayni olsun.
      cd "$cwd"
      export HOME="${raiHome}"

      umask 0027
      mkdir -p -m 0700 ${lib.escapeShellArgs dirs}
      mkdir -p -m 0700 "${agentCache name}/tmp"

      case "$cwd" in
        "$home_dir/YouTube" | "$home_dir/YouTube"/*)
          exec "${lib.getExe gpuPkg}" "$@"
          ;;
        *)
          exec "${lib.getExe basePkg}" "$@"
          ;;
      esac
    '';

  claudeWrapped = mkDispatcher {
    name = "claude";
    basePkg = jail "claude-base" claudeEntry claudeCombinators;
    gpuPkg = jail "claude-gpu" claudeEntry (claudeCombinators ++ gpuCombinators);
  };

  agyWrapped = mkDispatcher {
    name = "agy";
    basePkg = jail "agy-base" agyEntry agyCombinators;
    gpuPkg = jail "agy-gpu" agyEntry (agyCombinators ++ gpuCombinators);
  };

  tmpfilesFor = dir: "d ${dir} 0700 rai rai -";
in
{
  systemd.tmpfiles.rules = [
    # Ana proje klasorleri (dex'in salt-okunur erisimi icin 0750).
    "d ${raiHome}/Work 0750 rai rai -"
    "d ${raiHome}/YouTube 0750 rai rai -"
    "d ${raiHome}/Arabic 0750 rai rai -"
    "d ${raiHome}/NixConf 0750 rai rai -"

    "d ${raiHome}/.cache/agents 0700 rai rai -"
    "d ${agentCache "claude"}/tmp 0700 rai rai 3d"
    "d ${agentCache "agy"}/tmp 0700 rai rai 3d"
  ]
  ++ map tmpfilesFor (persistentDirs.claude ++ persistentDirs.agy);

  # Sandbox'li ajan komutlari yalnizca rai kullanicisina tanimlanir.
  users.users.rai.packages = [
    claudeWrapped
    agyWrapped
  ];
}
