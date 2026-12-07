{
  inputs,
  self,
  moduleWithSystem,
  ...
}: let
  theme = self.lib.theme;
  c = theme.roles;
in {
  flake.nixosModules.kitty = moduleWithSystem (
    {self'}: {
      environment.systemPackages = with self'.packages; [
        kitty
      ];
    }
  );
  perSystem = {
    pkgs,
    lib,
    ...
  }: {
    packages.kitty = let
      fira-mono = pkgs.nerd-fonts.fira-mono;
      fontsConf = pkgs.makeFontsConf {
        fontDirectories = [fira-mono];
      };
      # color0 .. color15 from the shared ANSI table
      ansiColors = lib.listToAttrs (lib.imap0 (i: v: lib.nameValuePair "color${toString i}" v) theme.ansi);
    in
      inputs.wrappers.wrappers.kitty.wrap {
        inherit pkgs;
        environment = {
          "FONTCONFIG_FILE" = "${fontsConf}";
        };
        font = {
          name = theme.font.monoStrict;
          size = theme.font.size;
        };
        settings =
          {
            font_size = theme.font.size;
            scrollbar = "never";
            pixel_scroll = false;
            window_padding_width = 9;
            background_opacity = 0.92;
            confirm_os_window_close = 0;
            enable_audio_bell = false;
            cursor_trail = 1;
            cursor_trail_start_threshold = 1;
            cursor_trail_color = c.accent;
            cursor_shape = "beam";
            allow_remote_control = true;

            foreground = c.text;
            background = c.base;
            selection_foreground = c.text;
            selection_background = c.surface0;
            cursor = c.text;
            cursor_text_color = c.base;
            url_color = c.info;
            active_border_color = c.accent;
            inactive_border_color = c.overlay;
            bell_border_color = c.yellow;
            active_tab_foreground = c.base;
            active_tab_background = c.accent;
            inactive_tab_foreground = c.subtext;
            inactive_tab_background = c.surface0;
            tab_bar_background = c.mantle;
          }
          // ansiColors;
        keybindings = {
          "ctrl+backspace" = "send_text all \\x17";
        };
      };
  };
}
