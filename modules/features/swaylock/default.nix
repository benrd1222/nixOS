# Screen locker
{
  inputs,
  self,
  moduleWithSystem,
  ...
}: let
  theme = self.lib.theme;
  c = builtins.mapAttrs (_: theme.bare) theme.roles;
in {
  flake.nixosModules.swaylock = moduleWithSystem ({self', ...}: {
    environment.systemPackages = with self'.packages; [
      swaylock
    ];
    security.pam.services.swaylock = {};
  });
  perSystem = {pkgs, ...}: let
    config-file = pkgs.writeText "swaylock.conf" ''
      ignore-empty-password
      show-failed-attempts
      indicator-radius=90
      indicator-thickness=8
      font=${theme.font.mono}

      color=${c.base}
      inside-color=${c.surface0}
      inside-clear-color=${c.surface0}
      inside-ver-color=${c.surface0}
      inside-wrong-color=${c.surface0}
      line-color=${c.base}
      line-clear-color=${c.base}
      line-ver-color=${c.base}
      line-wrong-color=${c.base}
      ring-color=${c.surface2}
      ring-clear-color=${c.yellow}
      ring-ver-color=${c.info}
      ring-wrong-color=${c.red}
      key-hl-color=${c.accent}
      bs-hl-color=${c.red}
      separator-color=${c.base}
      text-color=${c.text}
      text-clear-color=${c.yellow}
      text-ver-color=${c.info}
      text-wrong-color=${c.red}
    '';
  in {
    packages.swaylock = inputs.wrappers.lib.wrapPackage ({...}: {
      inherit pkgs;
      package = pkgs.swaylock;
      flags = {
        "--config" = config-file;
      };
    });
  };
}
