{inputs, ...}: {
  imports = [inputs.nix.devenvModules.r];
  rProject = {
    packages = rp:
      with rp; [
        # car
      ];
    rstudio.enable = true;
  };
}
