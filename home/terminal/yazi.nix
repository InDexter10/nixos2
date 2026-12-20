{ pkgs, ... }:

{
  programs.yazi = {
    enable = true;

    # nixpkgs varsayilanindan fzf, zoxide ve chafa cikarildi. ffmpeg,
    # imagemagick ve 7zz de yok: guvenilmeyen dosyalari imlec ustune gelince
    # ayristirirlar.
    package = pkgs.yazi.override {
      optionalDeps = with pkgs; [
        jq
        poppler-utils
        fd
        ripgrep
        resvg
      ];
    };

    enableFishIntegration = true;
    shellWrapperName = "y";

    # helix hex_steel_custom paleti. Hex verilir: terminal ANSI paleti Claude
    # Code dark-ansi rollerine ayarli, renk adlari yazi'de yanlis tonlara duser.
    # rules, dirs ve conds preset listelerinin yerine gecer.
    theme = {
      mgr = {
        cwd = {
          fg = "#71a0d6";
        };
        find_keyword = {
          fg = "#f23672";
          bold = true;
          underline = true;
        };
        find_position = {
          fg = "#f78c5e";
          bg = "reset";
          bold = true;
          italic = true;
        };
        marker_copied = {
          fg = "#c9d400";
          bg = "#c9d400";
        };
        marker_cut = {
          fg = "#ff4000";
          bg = "#ff4000";
        };
        marker_marked = {
          fg = "#42baff";
          bg = "#42baff";
        };
        marker_selected = {
          fg = "#f69c3c";
          bg = "#f69c3c";
        };
        count_copied = {
          fg = "#0e0e0d";
          bg = "#c9d400";
        };
        count_cut = {
          fg = "#0e0e0d";
          bg = "#ff4000";
        };
        count_selected = {
          fg = "#0e0e0d";
          bg = "#f69c3c";
        };
        border_style = {
          fg = "#5b5555";
        };
      };

      tabs = {
        active = {
          fg = "#d85c60";
          bg = "#141513";
          bold = true;
        };
        inactive = {
          fg = "#5b5555";
          bg = "#0e0e0d";
        };
      };

      mode = {
        normal_main = {
          fg = "#0e0e0d";
          bg = "#d4d987";
          bold = true;
        };
        normal_alt = {
          fg = "#d4d987";
          bg = "#0e0e0d";
        };
        select_main = {
          fg = "#0e0e0d";
          bg = "#f69c3c";
          bold = true;
        };
        select_alt = {
          fg = "#f69c3c";
          bg = "#0e0e0d";
        };
        unset_main = {
          fg = "#0e0e0d";
          bg = "#f23672";
          bold = true;
        };
        unset_alt = {
          fg = "#f23672";
          bg = "#0e0e0d";
        };
      };

      indicator = {
        parent = {
          bg = "#31353c";
        };
        current = {
          fg = "#080a0b";
          bg = "#4a9aa6";
        };
      };

      status = {
        overall = {
          fg = "#76797a";
          bg = "#0e0e0d";
        };
        perm_sep = {
          fg = "#5b5555";
        };
        perm_type = {
          fg = "#71a0d6";
        };
        perm_read = {
          fg = "#d4d987";
        };
        perm_write = {
          fg = "#d85c60";
        };
        perm_exec = {
          fg = "#f78c5e";
        };
        progress_normal = {
          fg = "#9bc1bb";
          bg = "#0e0e0d";
        };
        progress_error = {
          fg = "#ff4000";
          bg = "#0e0e0d";
        };
      };

      which = {
        mask = {
          bg = "#0e0e0d";
        };
        cand = {
          fg = "#f78c5e";
        };
        rest = {
          fg = "#5b5555";
        };
        desc = {
          fg = "#76797a";
        };
        separator_style = {
          fg = "#5b5555";
        };
      };

      confirm = {
        border = {
          fg = "#6e8789";
        };
        title = {
          fg = "#9bc1bb";
        };
      };

      spot = {
        border = {
          fg = "#6e8789";
        };
        title = {
          fg = "#9bc1bb";
        };
        tbl_col = {
          fg = "#9bc1bb";
        };
        tbl_cell = {
          fg = "#d4d987";
          reversed = true;
        };
      };

      notify = {
        title_info = {
          fg = "#dad7d5";
        };
        title_warn = {
          fg = "#ffbf00";
        };
        title_error = {
          fg = "#ff4000";
        };
      };

      pick = {
        border = {
          fg = "#6e8789";
        };
        active = {
          fg = "#d4d987";
          bold = true;
        };
      };

      input = {
        border = {
          fg = "#6e8789";
        };
        selected = {
          fg = "#080a0b";
          bg = "#4a9aa6";
        };
      };

      cmp = {
        border = {
          fg = "#6e8789";
        };
        active = {
          fg = "#d4d987";
          bold = true;
        };
      };

      tasks = {
        border = {
          fg = "#6e8789";
        };
        hovered = {
          fg = "#d4d987";
          bold = true;
        };
      };

      help = {
        on = {
          fg = "#f78c5e";
        };
        run = {
          fg = "#9bc1bb";
        };
        hovered = {
          fg = "#d4d987";
          bold = true;
        };
        footer = {
          fg = "#76797a";
          bg = "#0e0e0d";
        };
      };

      filetype.rules = [
        {
          mime = "image/*";
          fg = "#d4d987";
        }
        {
          mime = "{audio,video}/*";
          fg = "#f69c3c";
        }
        {
          mime = "application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}";
          fg = "#d85c60";
        }
        {
          mime = "application/{pdf,doc,rtf}";
          fg = "#b5c5c5";
        }
        {
          mime = "vfs/{absent,stale}";
          fg = "#5b5555";
        }
        {
          url = "*";
          is = "orphan";
          bg = "#591600";
        }
        {
          url = "*";
          is = "exec";
          fg = "#f78c5e";
        }
        {
          url = "*";
          is = "dummy";
          bg = "#591600";
        }
        {
          url = "*/";
          is = "dummy";
          bg = "#591600";
        }
        {
          url = "*/";
          fg = "#71a0d6";
          bold = true;
        }
      ];

      icon = {
        dirs = [ ];
        conds = [
          {
            "if" = "orphan";
            text = "";
            fg = "#ff4000";
          }
          {
            "if" = "link";
            text = "";
            fg = "#727b7c";
          }
          {
            "if" = "block";
            text = "";
            fg = "#d4d987";
          }
          {
            "if" = "char";
            text = "";
            fg = "#d4d987";
          }
          {
            "if" = "fifo";
            text = "";
            fg = "#d4d987";
          }
          {
            "if" = "sock";
            text = "";
            fg = "#d4d987";
          }
          {
            "if" = "sticky";
            text = "";
            fg = "#d4d987";
          }
          {
            "if" = "dummy";
            text = "";
            fg = "#ff4000";
          }
          {
            "if" = "dir & hovered";
            text = "";
            fg = "#71a0d6";
          }
          {
            "if" = "dir";
            text = "";
            fg = "#71a0d6";
          }
          {
            "if" = "exec";
            text = "";
            fg = "#f78c5e";
          }
          {
            "if" = "!dir";
            text = "";
            fg = "#76797a";
          }
        ];
      };
    };

    settings = {
      mgr = {
        ratio = [
          1
          3
          3
        ];
        sort_by = "natural";
        show_hidden = true;
        linemode = "mtime";
      };

      opener = {
        edit = [
          {
            run = "hx %s";
            block = true;
            desc = "Helix";
          }
        ];
        system = [
          {
            run = "handlr open %s";
            orphan = true;
            desc = "Sistem";
          }
        ];
        firefox = [
          {
            run = "flatpak run --file-forwarding org.mozilla.firefox @@ %s @@";
            orphan = true;
            desc = "Firefox";
          }
        ];
      };

      # MIME turleri x- oneki atilmis halde eslesir (inode/x-empty -> inode/empty).
      open.rules = [
        {
          mime = "text/html";
          use = [
            "system"
            "edit"
          ];
        }
        {
          mime = "text/*";
          use = "edit";
        }
        {
          mime = "application/{json,ndjson,javascript,shellscript,xml,toml,yaml}";
          use = "edit";
        }
        {
          mime = "inode/empty";
          use = "edit";
        }
        {
          mime = "application/pdf";
          use = [
            "system"
            "firefox"
          ];
        }
        {
          url = "*";
          use = "system";
        }
      ];

      # Asagidaki turlerin varsayilan eklentileri ffmpeg, magick veya 7zz
      # cagirir. "file" yalnizca dosya turunu gosterir, "noop" hicbir sey yapmaz.
      plugin = {
        prepend_previewers = [
          {
            mime = "image/{avif,hei?,jxl}";
            run = "file";
          }
          {
            mime = "{video,font}/*";
            run = "file";
          }
          {
            mime = "application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*,debian*-package,redhat-package-manager,rpm,android.package-archive,iso9660-image,qemu-disk,ms-wim,apple-diskimage,virtualbox-vhd,virtualbox-vhdx,ms-opentype}";
            run = "file";
          }
          {
            url = "*.{AppImage,appimage,img,fat,ext,ext2,ext3,ext4,squashfs,ntfs,hfs,hfsx}";
            run = "file";
          }
        ];
        prepend_preloaders = [
          {
            mime = "image/{avif,hei?,jxl}";
            run = "noop";
          }
          {
            mime = "{video,font}/*";
            run = "noop";
          }
          {
            mime = "application/ms-opentype";
            run = "noop";
          }
        ];
        prepend_spotters = [
          {
            mime = "image/{avif,hei?,jxl}";
            run = "file";
          }
          {
            mime = "video/*";
            run = "file";
          }
        ];
      };
    };
  };
}
