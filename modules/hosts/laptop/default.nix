{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.msibd = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      desktop
      laptopConfiguration
      development
      gaming
      upower
    ];
  };
}
