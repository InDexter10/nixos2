{ pkgs, ... }:

{
  home.packages = with pkgs; [
    xdg-utils
    handlr-regex
  ];
  xdg.mime.enable = true;
  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      "image/jpeg" = [ "org.kde.gwenview.desktop" ];
      "image/png" = [ "org.kde.gwenview.desktop" ];
      "image/webp" = [ "org.kde.gwenview.desktop" ];
      "image/gif" = [ "org.kde.gwenview.desktop" ];
      "image/bmp" = [ "org.kde.gwenview.desktop" ];
      "image/svg+xml" = [ "org.kde.gwenview.desktop" ];
      "image/tiff" = [ "org.kde.okular.desktop" ];

      "application/pdf" = [ "org.kde.okular.desktop" ];
      "application/epub+zip" = [ "org.kde.okular.desktop" ];

      "application/udf" = [ "uyap-editor.desktop" ];

      "video/mp4" = [ "io.mpv.Mpv.desktop" ];
      "video/x-matroska" = [ "io.mpv.Mpv.desktop" ];
      "video/webm" = [ "io.mpv.Mpv.desktop" ];
      "video/avi" = [ "io.mpv.Mpv.desktop" ];
      "video/quicktime" = [ "io.mpv.Mpv.desktop" ];
      "audio/mpeg" = [ "io.mpv.Mpv.desktop" ];
      "audio/vnd.wave" = [ "io.mpv.Mpv.desktop" ];

      "text/html" = [ "org.mozilla.firefox.desktop" ];
      "x-scheme-handler/http" = [ "org.mozilla.firefox.desktop" ];
      "x-scheme-handler/https" = [ "org.mozilla.firefox.desktop" ];
      "x-scheme-handler/about" = [ "org.mozilla.firefox.desktop" ];
      "x-scheme-handler/unknown" = [ "org.mozilla.firefox.desktop" ];
    };
  };
}
