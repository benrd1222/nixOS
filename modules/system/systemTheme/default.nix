# System-wide look: GTK theme, icons, cursor, fonts and the TTY palette.
{self, ...}: {
  flake.nixosModules.systemTheme = {...}: {
    imports = with self.nixosModules; [
      nordFonts
      nordCursors
      nordicGtk
      nordTty
    ];
  };
}
