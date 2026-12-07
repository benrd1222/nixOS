# Steam with Proton-GE and protontricks.
{moduleWithSystem, ...}: {
  flake.nixosModules.steam = moduleWithSystem ({
    pkgs,
    unfreePkgs,
    ...
  }: {
    programs.steam = {
      enable = true;
      protontricks.enable = true;
      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];
      package = unfreePkgs.steam;
    };
    # Steam is an X11 application. Niri starts xwayland-satellite on demand
    # for it; the package is installed by the niri feature.
  });
}
