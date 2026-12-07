{
  self,
  moduleWithSystem,
  ...
}: {
  flake.nixosModules.desktop = moduleWithSystem ({pkgs, ...}: let
    modules = with self.nixosModules; [
      core
      niri
      greetd
      network
    ];
  in {
    imports = modules;

    # The desktop system needs a file browser, might want to make the niri module bring nemo instead of adding it here
    programs.firefox.enable = true;
    environment.systemPackages = with pkgs; [
      mpv
      nemo
    ];
  });
}
