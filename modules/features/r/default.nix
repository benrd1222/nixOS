# R: system-wide R and RStudio, a devenv module for projects, and the shared
# base package set.
{inputs, ...}: let
  baseRPackages = rp:
    with rp; [
      tidyverse
      devtools
      rmarkdown
      knitr
      languageserver
    ];

  unstableFor = system: inputs.nixpkgs-unstable.legacyPackages.${system};

  # WORKAROUND (Nov 2026): unstable's RStudio fails to build with
  #   ln: failed to create symbolic link 'dependencies/dictionaries/en_AU.aff': File exists
  rstudioFor = upkgs:
    upkgs.rstudio.override {
      hunspellDicts = {inherit (upkgs.hunspellDicts) en_US;};
    };

  # R / RStudio wrapped with a list of R packages, all from one nixpkgs
  mkR = upkgs: packages: upkgs.rWrapper.override {inherit packages;};
  mkRStudio = upkgs: packages:
    upkgs.rstudioWrapper.override {
      inherit packages;
      rstudio = rstudioFor upkgs;
    };
in {
  flake.nixosModules.r = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.features.r;
    upkgs = unstableFor pkgs.stdenv.hostPlatform.system;
    rPkgs = cfg.basePackages ++ cfg.extraPackages upkgs.rPackages;
  in {
    options.features.r = {
      basePackages = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = baseRPackages upkgs.rPackages;
        defaultText = lib.literalExpression "baseRPackages nixpkgs-unstable.rPackages";
      };

      extraPackages = lib.mkOption {
        type = lib.types.functionTo (lib.types.listOf lib.types.package);
        default = _: [];
        example = lib.literalExpression "rp: [ rp.brms rp.targets ]";
      };

      rstudio.enable = lib.mkEnableOption "RStudio" // {default = true;};
    };

    config.environment.systemPackages =
      [
        (mkR upkgs rPkgs)
        pkgs.pandoc
      ]
      ++ lib.optional cfg.rstudio.enable (mkRStudio upkgs rPkgs);
  };

  # ---------------------------------------------------------------------------
  # devenv module: R projects import this from their devenv.nix
  #
  #   devenv.yaml                         devenv.nix
  #     inputs:                             { inputs, ... }: {
  #       nord:                               imports = [ inputs.nord.devenvModules.r ];
  #         url: path:/home/benjad/nord-nixos rProject.packages = rp: [ rp.brms ];
  #       nixpkgs:                          }
  #         follows: nord/nixpkgs
  #
  # ---------------------------------------------------------------------------
  flake.devenvModules.r = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.rProject;
    upkgs = unstableFor pkgs.stdenv.hostPlatform.system;
    rPkgs = baseRPackages upkgs.rPackages ++ cfg.packages upkgs.rPackages;
  in {
    options.rProject = {
      enable = lib.mkEnableOption "R with the system's base package set" // {default = true;};

      packages = lib.mkOption {
        type = lib.types.functionTo (lib.types.listOf lib.types.package);
        default = _: [];
        example = lib.literalExpression "rp: [ rp.brms rp.targets ]";
      };

      rstudio.enable = lib.mkEnableOption "RStudio with this project's packages";

      label = lib.mkOption {
        type = lib.types.str;
        default = "󰟔 R/blue";
        description = ''Prompt label, as "text/colour" (DEVSHELL_NAME).'';
      };
    };

    config = lib.mkIf cfg.enable {
      languages.r = {
        enable = true;
        package = mkR upkgs rPkgs;
        # languageserver is already in the base set.
        lsp.enable = false;
      };

      packages =
        [pkgs.pandoc]
        ++ lib.optional cfg.rstudio.enable (mkRStudio upkgs rPkgs);

      env.DEVSHELL_NAME = lib.mkDefault cfg.label;
    };
  };

  # Standalone packages: `nix run .#myR`, `nix run .#myRStudio`
  perSystem = {
    inputs',
    pkgs,
    lib,
    ...
  }: let
    upkgs = inputs'.nixpkgs-unstable.legacyPackages;
  in {
    packages =
      {
        myR = mkR upkgs (baseRPackages upkgs.rPackages);
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        myRStudio = mkRStudio upkgs (baseRPackages upkgs.rPackages);
      };
  };

  # Exported for anythign using R to start from the same base packages
  flake.lib.rBasePackages = baseRPackages;
}
