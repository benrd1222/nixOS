# Nvim is pulled form personal repository
# need to run nix flake update nvim if any upstream changes need to be updates
{moduleWithSystem, ...}: {
  flake.nixosModules.nvim = moduleWithSystem ({self', ...}: {
    programs.neovim = {
      enable = true;
      package = self'.packages.nvim;
    };
  });
  perSystem = {inputs', ...}: {
    packages.nvim = inputs'.nvim.packages.default;
  };
}
