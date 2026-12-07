{self, ...}: {
  flake.nixosModules.user = {pkgs, ...}: let
    modules = with self.nixosModules; [
      zsh
    ];
  in {
    imports = modules;
    users.users.benjad = {
      isNormalUser = true;
      initialPassword = "password";
      shell = pkgs.zsh;
      extraGroups = [
        "wheel"
        "networkmanager"
      ];
    };
  };
}
