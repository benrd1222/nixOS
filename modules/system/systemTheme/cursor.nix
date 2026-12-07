{self, ...}: let
  theme = self.lib.theme;
in {
  flake.nixosModules.nordCursors = {
    pkgs,
    lib,
    ...
  }: {
    environment.systemPackages = with pkgs; [
      nordzy-cursor-theme
    ];

    # XCURSOR_* covers XWayland and toolkits that do not read dconf.
    environment.variables = {
      XCURSOR_THEME = theme.gtk.cursor;
      XCURSOR_SIZE = toString theme.gtk.cursorSize;
    };

    programs.dconf.profiles.user.databases = [
      {
        lockAll = false;
        settings = {
          "org/gnome/desktop/interface" = {
            cursor-theme = theme.gtk.cursor;
            cursor-size = lib.gvariant.mkInt32 theme.gtk.cursorSize;
            font-name = "${theme.font.mono} ${toString theme.font.size}";
          };
        };
      }
    ];
  };
}
