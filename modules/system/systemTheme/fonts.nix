{self, ...}: let
  theme = self.lib.theme;
in {
  flake.nixosModules.nordFonts = {pkgs, ...}: {
    fonts = {
      packages = with pkgs.nerd-fonts; [
        fira-mono
      ];
      fontconfig.defaultFonts.monospace = [theme.font.mono];
    };
  };
}
