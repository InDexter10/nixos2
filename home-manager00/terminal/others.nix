{ lib, ... }:

let
  # yazi temasinin renkleri. ANSI kirmizi/yesil/mavi Claude Code dark-ansi
  # rolleri icin koyu, bu yuzden truecolor SGR verilir.
  ext = sgr: exts: map (e: "*.${e}=${sgr}") exts;
in
{
  # ls, tree ve fd okur. Verilmeyen turler ls'in yerlesik varsayilanini kullanir.
  home.sessionVariables.LS_COLORS = lib.concatStringsSep ":" (
    [
      "di=1;38;2;113;160;214" # 71a0d6
      "ln=38;2;114;123;124" # 727b7c
      "or=38;2;255;64;0" # ff4000
      "mi=38;2;255;64;0"
      "ex=38;2;247;140;94" # f78c5e
      "pi=38;2;212;217;135" # d4d987
      "so=38;2;212;217;135"
      "bd=38;2;212;217;135"
      "cd=38;2;212;217;135"
      "st=38;2;212;217;135"
      "su=1;38;2;255;191;0" # ffbf00
      "sg=1;38;2;255;191;0"
      "ca=1;38;2;255;191;0"
      "tw=1;38;2;255;191;0"
      "ow=1;38;2;255;191;0"
    ]
    ++ ext "38;2;212;217;135" [
      "png"
      "jpg"
      "jpeg"
      "gif"
      "webp"
      "svg"
      "avif"
    ]
    ++ ext "38;2;246;156;60" [
      "mp3"
      "flac"
      "ogg"
      "opus"
      "wav"
      "mp4"
      "mkv"
      "webm"
      "mov"
    ]
    ++ ext "38;2;216;92;96" [
      "zip"
      "tar"
      "gz"
      "xz"
      "zst"
      "bz2"
      "7z"
      "rar"
    ]
    ++ ext "38;2;181;197;197" [ "pdf" ]
  );
}
