# btop system monitor, themed from the shared palette.
{
  self,
  moduleWithSystem,
  ...
}: let
  theme = self.lib.theme;
  c = theme.colors;
  r = theme.roles;

  # btop theme file format: theme[key]="#RRGGBB"; an empty value means use terminal
  entries = {
    main_bg = "";
    main_fg = r.text;
    title = r.accent2;
    hi_fg = r.accent;
    selected_bg = r.surface1;
    selected_fg = r.bright;
    inactive_fg = r.overlay;
    graph_text = r.muted;
    meter_bg = r.surface1;
    proc_misc = r.info;

    # Box outlines, one Aurora colour each
    cpu_box = c.greenDim;
    mem_box = c.yellowDim;
    net_box = c.redDim;
    proc_box = c.magentaDim;
    div_line = r.overlay;

    # Graphs and meters (start / mid / end of each gradient)
    temp_start = c.green;
    temp_mid = c.yellow;
    temp_end = c.red;
    cpu_start = c.green;
    cpu_mid = c.yellow;
    cpu_end = c.red;
    free_start = c.greenDim;
    free_mid = c.green;
    free_end = c.greenBright;
    cached_start = c.blue1;
    cached_mid = c.blue2;
    cached_end = c.cyan;
    available_start = c.yellowDim;
    available_mid = c.yellow;
    available_end = c.yellowBright;
    used_start = c.orangeDim;
    used_mid = c.orange;
    used_end = c.red;
    download_start = c.magentaDim;
    download_mid = c.magenta;
    download_end = c.magentaBright;
    upload_start = c.orangeDim;
    upload_mid = c.orange;
    upload_end = c.orangeBright;
    process_start = c.green;
    process_mid = c.yellow;
    process_end = c.red;

    # Process list states.
    proc_pause_bg = c.red;
    proc_follow_bg = c.magenta;
    proc_banner_bg = r.surface1;
    proc_banner_fg = r.text;
    followed_bg = c.magenta;
    followed_fg = r.base;
  };

  themeText =
    "# Generated from modules/system/systemTheme/palette.nix\n"
    + builtins.concatStringsSep "" (
      builtins.attrValues (builtins.mapAttrs (key: value: "theme[${key}]=\"${value}\"\n") entries)
    );
in {
  flake.nixosModules.btop = moduleWithSystem ({self', ...}: {
    environment.systemPackages = [
      self'.packages.btop
    ];
  });

  perSystem = {
    pkgs,
    lib,
    ...
  }: let
    themesDir = pkgs.writeTextDir "nordic.theme" themeText;
  in {
    packages.btop = pkgs.writeShellApplication {
      name = "btop";
      text = ''
        conf="''${XDG_CONFIG_HOME:-$HOME/.config}/btop/btop.conf"
        if [ ! -e "$conf" ]; then
          mkdir -p "$(dirname "$conf")"
          printf 'color_theme = "nordic"\n' > "$conf"
        fi
        exec ${lib.getExe pkgs.btop} --themes-dir ${themesDir} "$@"
      '';
    };
  };
}
