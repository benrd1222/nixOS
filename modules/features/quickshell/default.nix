# A rewrite of git.voidarc.co.uk/voidarc/quickshell, which was written against Hyprland's
# IPC.
#
# Color.js is generated from the palette at build time and replaces the copy
#   quickshell -p modules/features/quickshell/config
{
  moduleWithSystem,
  self,
  inputs,
  ...
}: let
  theme = self.lib.theme;
in {
  flake.nixosModules.quickshell = moduleWithSystem ({self', ...}: {
    environment.systemPackages = with self'.packages; [
      quickshell
    ];
  });
  perSystem = {
    pkgs,
    lib,
    ...
  }: let
    colorJs = pkgs.writeText "Color.js" (
      "// Generated from modules/system/systemTheme/palette.nix\n.pragma library\n\n"
      + lib.concatStrings (lib.mapAttrsToList (name: value: "var ${name} = \"${value}\";\n") theme.roles)
    );
    configDir = pkgs.runCommand "voidbar-niri" {} ''
      cp -r ${./config} $out
      chmod -R u+w $out
      cp ${colorJs} $out/Color.js
    '';
  in {
    packages.quickshell = inputs.wrappers.wrappers.quickshell.wrap {
      inherit pkgs;
      configDir = configDir;
      configFile = "${configDir}/shell.qml";
    };
  };
}
