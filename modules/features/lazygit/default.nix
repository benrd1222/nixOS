{
  self,
  inputs,
  ...
}: let
  c = self.lib.theme.roles;
in {
  flake.nixosModules.lazygit = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      self.packages.${pkgs.stdenv.hostPlatform.system}.lazygit
    ];
  };
  perSystem = {pkgs, ...}: let
    config-file = pkgs.writeText "config.yml" ''
      gui:
        nerdFontsVersion: "3"
        theme:
          activeBorderColor: ['${c.accent}', bold]
          inactiveBorderColor: ['${c.overlay}']
          searchingActiveBorderColor: ['${c.yellow}', bold]
          optionsTextColor: ['${c.info}']
          selectedLineBgColor: ['${c.surface1}']
          inactiveViewSelectedLineBgColor: ['${c.surface0}']
          cherryPickedCommitFgColor: ['${c.magenta}']
          cherryPickedCommitBgColor: ['${c.surface2}']
          markedBaseCommitFgColor: ['${c.yellow}']
          markedBaseCommitBgColor: ['${c.surface2}']
          unstagedChangesColor: ['${c.red}']
          defaultFgColor: ['${c.text}']

      customCommands:
        - key: 'p'
          context: 'global'
          command: 'git pull --recurse-submodules'
          loadingText: 'Pulling with submodules'
          output: 'log'
        - key: '<c-p>'
          context: 'global'
          command: 'git pull'
          loadingText: 'Pulling remote repo'
          output: 'log'
    '';
  in {
    packages.lazygit = inputs.wrappers.lib.wrapPackage ({...}: {
      inherit pkgs;
      package = pkgs.lazygit;
      flags = {
        "--use-config-file" = config-file;
      };
    });
  };
}
