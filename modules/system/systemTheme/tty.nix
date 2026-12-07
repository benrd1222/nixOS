{self, ...}: let
  theme = self.lib.theme;
in {
  flake.nixosModules.nordTty = {lib, ...}: {
    console.colors = map theme.bare ([theme.roles.base] ++ lib.tail theme.ansi);
  };
}
