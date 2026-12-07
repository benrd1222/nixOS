{self, ...}: let
  theme = self.lib.theme;
in {
  flake.nixosModules.nordicGtk = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      # There is no GTK theme that matches the aroura forward theming like nordiv.nvim
      nordic
      papirus-nord
    ];

    # libadwaita app renders badly; it will then use stock Adwaita dark.
    environment.variables.GTK_THEME = theme.gtk.theme;

    programs = {
      xfconf.enable = true;
      dconf = {
        enable = true;
        profiles.user.databases = [
          {
            lockAll = false;
            settings = {
              "org/gnome/desktop/interface" = {
                gtk-theme = theme.gtk.theme;
                icon-theme = theme.gtk.icons;
                color-scheme = "prefer-dark";
              };
            };
          }
        ];
      };
    };
  };
}
