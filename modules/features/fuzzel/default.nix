# Graphical application launcher
{
  inputs,
  self,
  moduleWithSystem,
  ...
}: let
  theme = self.lib.theme;
  c = theme.roles;
  rgba = colour: alpha: "${theme.bare colour}${alpha}";
in {
  flake.nixosModules.fuzzel = moduleWithSystem ({self', ...}: {
    environment.systemPackages = with self'.packages; [
      fuzzel
    ];
  });
  perSystem = {
    pkgs,
    lib,
    self',
    ...
  }: let
    config-file = pkgs.writeText "fuzzel.ini" ''
      [main]
      font=${theme.font.mono}:size=12
      terminal=${lib.getExe self'.packages.kitty} -e
      icon-theme=${theme.gtk.icons}
      prompt="> "
      lines=10
      width=40
      horizontal-pad=16
      vertical-pad=12
      inner-pad=8

      [colors]
      background=${rgba c.base "f2"}
      text=${rgba c.text "ff"}
      match=${rgba c.accent "ff"}
      selection=${rgba c.surface1 "ff"}
      selection-text=${rgba c.bright "ff"}
      selection-match=${rgba c.accent2 "ff"}
      border=${rgba c.accent "ff"}

      [border]
      width=2
      radius=10
    '';
  in {
    packages.fuzzel = inputs.wrappers.lib.wrapPackage ({...}: {
      inherit pkgs;
      package = pkgs.fuzzel;
      flags = {
        "--config" = config-file;
      };
    });
  };
}
