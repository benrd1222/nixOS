{
  self,
  moduleWithSystem,
  ...
}: {
  flake.nixosModules.development = moduleWithSystem ({pkgs, ...}: let
    modules = with self.nixosModules; [
      git
      nvim
      lazygit
      r
      btop
    ];
  in {
    imports = modules;
    environment.systemPackages = with pkgs; [
      devenv
    ];
  });
}
