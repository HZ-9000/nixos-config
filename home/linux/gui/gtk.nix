{ pkgs, myvars, ... }:
let
  inherit (myvars.theme) font cursor;
in
{
  fonts.fontconfig.enable = true;

  gtk = {
    enable = true;
    gtk3.extraCss = ''
      @import url("noctalia.css");
    '';
    font = {
      name = font.ui;
      inherit (font) size;
    };
    cursorTheme = {
      inherit (cursor) name size;
      package = pkgs.${cursor.package};
    };
  };

  xdg.configFile."gtk-3.0/gtk.css".force = true;

  home.pointerCursor = {
    enable = true;
    inherit (cursor) name size;
    package = pkgs.${cursor.package};
  };
}
