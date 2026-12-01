{
  config,
  lib,
  pkgs,
  ...
}:
let
  palettes = {
    dark = {
      bg = "#1e222a";
      panel = "#282c34";
      element = "#353b45";
      grey = "#42464e";
      comment = "#565c64";
      fg = "#abb2bf";
      red = "#e06c75";
      yellow = "#e5c07b";
      green = "#98c379";
      cyan = "#56b6c2";
      blue = "#61afef";
      purple = "#c678dd";
    };
    light = {
      bg = "#fafafa";
      panel = "#eaeaeb";
      element = "#d4d4d5";
      grey = "#b7b7b8";
      comment = "#b0b0b1";
      fg = "#383a42";
      red = "#d84a3d";
      yellow = "#c18401";
      green = "#50a14f";
      cyan = "#0070a8";
      blue = "#4078f2";
      purple = "#a626a4";
    };
  };

  mkFlavor =
    name: p:
    pkgs.linkFarm "${name}.yazi" [
      {
        name = "flavor.toml";
        path = (pkgs.formats.toml { }).generate "flavor.toml" {
          mgr = {
            cwd.fg = p.cyan;
            find_keyword = {
              fg = p.yellow;
              bold = true;
              italic = true;
              underline = true;
            };
            find_position = {
              fg = p.purple;
              bold = true;
              italic = true;
            };
            marker_copied = {
              fg = p.green;
              bg = p.green;
            };
            marker_cut = {
              fg = p.red;
              bg = p.red;
            };
            marker_marked = {
              fg = p.cyan;
              bg = p.cyan;
            };
            marker_selected = {
              fg = p.yellow;
              bg = p.yellow;
            };
            count_copied = {
              fg = p.bg;
              bg = p.green;
            };
            count_cut = {
              fg = p.bg;
              bg = p.red;
            };
            count_selected = {
              fg = p.bg;
              bg = p.yellow;
            };
            border_style.fg = p.grey;
          };

          tabs = {
            active = {
              fg = p.bg;
              bg = p.blue;
              bold = true;
            };
            inactive = {
              fg = p.blue;
              bg = p.panel;
            };
          };

          mode = {
            normal_main = {
              fg = p.bg;
              bg = p.blue;
              bold = true;
            };
            normal_alt = {
              fg = p.blue;
              bg = p.panel;
            };
            select_main = {
              fg = p.bg;
              bg = p.purple;
              bold = true;
            };
            select_alt = {
              fg = p.purple;
              bg = p.panel;
            };
            unset_main = {
              fg = p.bg;
              bg = p.red;
              bold = true;
            };
            unset_alt = {
              fg = p.red;
              bg = p.panel;
            };
          };

          indicator = {
            parent.bg = p.element;
            current.bg = p.element;
          };

          status = {
            perm_sep.fg = p.comment;
            perm_type.fg = p.green;
            perm_read.fg = p.yellow;
            perm_write.fg = p.red;
            perm_exec.fg = p.cyan;
            progress_normal = {
              fg = p.green;
              bg = p.panel;
            };
            progress_error = {
              fg = p.yellow;
              bg = p.red;
            };
          };

          which = {
            border.fg = p.blue;
            cand.fg = p.cyan;
            rest.fg = p.comment;
            desc.fg = p.purple;
            separator_style.fg = p.comment;
          };

          notify = {
            title_info.fg = p.green;
            title_warn.fg = p.yellow;
            title_error.fg = p.red;
          };

          filetype.rules = [
            {
              mime = "**/image/*";
              fg = p.yellow;
            }
            {
              mime = "**/{audio,video}/*";
              fg = p.purple;
            }
            {
              mime = "**/application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}";
              fg = p.red;
            }
            {
              mime = "**/application/{pdf,doc,rtf}";
              fg = p.cyan;
            }
            {
              mime = "vfs/{absent,stale}";
              fg = p.comment;
            }
            {
              url = "*";
              is = "orphan";
              bg = p.red;
            }
            {
              url = "*";
              is = "exec";
              fg = p.green;
            }
            {
              url = "*";
              is = "dummy";
              bg = p.red;
            }
            {
              url = "*/";
              is = "dummy";
              bg = p.red;
            }
            {
              url = "*/";
              fg = p.blue;
            }
          ];
        };
      }
    ];
in
{
  options.custom.yazi.enable = lib.mkEnableOption "yazi file manager";

  config = lib.mkIf config.custom.yazi.enable {
    programs.yazi = {
      enable = true;
      shellWrapperName = "y";
      flavors = {
        base46-onedark = mkFlavor "base46-onedark" palettes.dark;
        base46-onelight = mkFlavor "base46-onelight" palettes.light;
      };
      keymap = {
        input.prepend_keymap = [
          {
            on = "<Esc>";
            run = "close";
            desc = "cancel input";
          }
        ];
      };
      theme.flavor = {
        dark = "base46-onedark";
        light = "base46-onelight";
      };
    };
  };
}
