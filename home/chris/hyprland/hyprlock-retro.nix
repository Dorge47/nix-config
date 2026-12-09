{ pkgs, ... }:
let
  uiFont = "Px437 IBM VGA 8x16";
  clockFont = "Px437 IBM BIOS";

  cobalt = "rgb(000080)";
  panelGray = "rgb(c0c0c0)";
  ink = "rgb(101010)";
  ivory = "rgb(fff9dc)";
  clear = "rgba(00000000)";

  # Center each widget on its own output. A blank monitor repeats it everywhere.
  centered = {
    monitor = "";
    halign = "center";
    valign = "center";
  };

  rectangle =
    { size, position, color, zindex, border_size ? 0 }:
    centered // {
      inherit size position color zindex border_size;
      border_color = ink;
      rounding = 0;
    };
in
{
  home.packages = [ pkgs.ultimate-oldschool-pc-font-pack ];
  fonts.fontconfig.enable = true;

  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        hide_cursor = true;
      };

      animations = {
        enabled = false;
      };

      background = {
        monitor = "";
        color = cobalt;
      };

      shape = [
        # Date plaque and its offset shadow.
        (rectangle {
          size = "350, 50";
          position = "9, -3.7%";
          color = "rgb(000000)";
          zindex = 0;
        })
        (rectangle {
          size = "350, 50";
          position = "0, -2.9%";
          color = panelGray;
          border_size = 2;
          zindex = 1;
        })

        # Password dialog, with two nested outlines over a hard shadow.
        (rectangle {
          size = "42%, 19%";
          position = "0.75%, -23.35%";
          color = "rgb(000000)";
          zindex = 0;
        })
        (rectangle {
          size = "42%, 19%";
          position = "0, -22%";
          color = panelGray;
          zindex = 1;
        })
        (rectangle {
          size = "41.1%, 17.3%";
          position = "0, -22%";
          color = clear;
          border_size = 2;
          zindex = 2;
        })
        (rectangle {
          size = "40.4%, 16.1%";
          position = "0, -22%";
          color = clear;
          border_size = 2;
          zindex = 2;
        })
        # Break the top two border lines behind the title.
        (rectangle {
          size = "280, 37";
          position = "0, -14.1%";
          color = panelGray;
          zindex = 3;
        })
      ];

      label = [
        (centered // {
          text = "$TIME";
          font_family = clockFont;
          font_size = 172;
          color = ivory;
          position = "0, 17%";
          zindex = 4;
        })
        (centered // {
          text = "cmd[update:60000] LC_ALL=C ${pkgs.coreutils}/bin/date '+%^a %d %^b %Y'";
          font_family = uiFont;
          font_size = 28;
          color = cobalt;
          position = "0, -2.9%";
          zindex = 4;
        })
        (centered // {
          text = "Unlock session";
          font_family = uiFont;
          font_size = 28;
          color = cobalt;
          position = "0, -14.1%";
          zindex = 4;
        })
        (centered // {
          text = "Password:";
          font_family = uiFont;
          font_size = 28;
          color = ink;
          position = "-13.5%, -22%";
          zindex = 4;
        })
      ];

      input-field = centered // {
        size = "24%, 4.5%";
        position = "6.5%, -22%";
        rounding = 0;
        outline_thickness = 0;
        inner_color = "rgb(0000b0)";
        check_color = "rgb(36368a)";
        fail_color = "rgb(800000)";
        capslock_color = "rgb(6a4200)";

        font_family = uiFont;
        font_color = ivory;
        fade_on_empty = false;
        placeholder_text = "";
        fail_text = "$PAMFAIL";

        # Hyprlock renders these glyphs with the input field's font_family.
        hide_input = false;
        dots_text_format = "*";
        dots_center = false;
        dots_size = 0.58;
        dots_spacing = 0.1;
        zindex = 4;
      };
    };
  };
}
