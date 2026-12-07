# otter-launcher: a terminal launcher driven by short prefixes ("nix firefox"
# searches nixpkgs, "bl" opens Bluetooth, anything else launches an app).
# Type "?" in it for the list of modules, which are defined in ./config.toml.
{
  inputs,
  self,
  moduleWithSystem,
  ...
}: let
  theme = self.lib.theme;

  image = ./image.png;

  # Width of the image in terminal columns.
  imageColumns = 24;
in {
  flake.nixosModules.otter-launcher = moduleWithSystem ({self', ...}: {
    environment.systemPackages = [
      self'.packages.otter-launcher
    ];
  });
  perSystem = {
    pkgs,
    inputs',
    ...
  }: {
    packages = {
      otter-launcher = let
        # config.toml is plain TOML with a few placeholders filled in here.
        final-config = pkgs.writeText "config.toml" (
          builtins.replaceStrings
          ["@ACCENT@" "@IMAGE_PATH@" "@IMAGE_COLUMNS@"]
          [theme.roles.accent "${image}" (toString imageColumns)]
          (builtins.readFile ./config.toml)
        );
      in
        inputs.wrappers.lib.wrapPackage ({...}: {
          inherit pkgs;
          package = inputs'.otter-launcher.packages.default;
          runtimePkgs = with pkgs; [
            fsel
            bluetui
          ];
          flags = {
            "-c" = final-config;
          };
        });
    };
  };
}
