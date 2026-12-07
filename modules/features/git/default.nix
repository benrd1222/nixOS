{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.git = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.features.git;

    # Normalise directory names
    withSlash = dir: lib.removeSuffix "/" dir + "/";

    # Each directory's settings become a small gitconfig file in the store,
    # pulled in with [includeIf "gitdir:<dir>/"]
    mkInclude = dir: settings: {
      name = "gitdir:${withSlash dir}";
      value.path =
        pkgs.writeText
        "gitconfig-${lib.strings.sanitizeDerivationName dir}"
        (lib.generators.toGitINI settings);
    };
  in {
    options.features.git = {
      userName = lib.mkOption {
        type = lib.types.str;
        default = "Benjamin Daniel";
      };

      userEmail = lib.mkOption {
        type = lib.types.str;
        default = "benjaminclaydaniel@gmail.com";
      };

      defaultBranch = lib.mkOption {
        type = lib.types.str;
        default = "main";
      };

      sshKey = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "~/.ssh.id_ed25519_personal";
        description = "default key to use if not in work directory";
      };

      extraConfig = lib.mkOption {
        type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
        default = {};
        example = {pull.rebase = true;};
        description = "Any other global git settings.";
      };

      directoryConfigs = lib.mkOption {
        type = lib.types.attrsOf (lib.types.attrsOf (lib.types.attrsOf lib.types.anything));
        default = {};
        example = {
          "~/Projects/UM/" = {user.email = "uniqname@umich.edu";};
        };
        description = "Settings that apply only to repos under a directory.";
      };
    };

    config.programs.git = {
      enable = true;
      config =
        [
          (lib.recursiveUpdate
            ({
                user.name = cfg.userName;
                user.email = cfg.userEmail;
                init.defaultBranch = cfg.defaultBranch;
              }
              // lib.optionalAttrs (cfg.sshKey != null) {
                core.sshCommand = "ssh -i ${cfg.sshKey} -o IdentitiesOnly=yes";
              })
            cfg.extraConfig)
        ]
        ++ lib.optional (cfg.directoryConfigs != {})
        {includeIf = lib.mapAttrs' mkInclude cfg.directoryConfigs;};
    };
  };
}
