{inputs, ...}: {
  # This was a file in the original arc config that I didn't really understand. Had it commeneted on to learn about it

  # A second copy of nixpkgs that allows unfree packages, available to every
  # perSystem block and (through moduleWithSystem) to NixOS modules as the
  # `unfreePkgs` argument. It exists because `nixpkgs.config.allowUnfree`
  # below only affects the NixOS system's `pkgs`, not the `pkgs` that
  # flake-parts hands to perSystem when building the wrapped packages.
  perSystem = {system, ...}: {
    _module.args.unfreePkgs = import inputs.nixpkgs {
      inherit system;
      config.allowUnfree = true;
    };
  };

  flake.nixosModules.nix = {...}: {
    nix = {
      # The flake registry maps short names to flakes, so that
      # `nix run nixpkgs#hello` knows what "nixpkgs" means. The original
      # config added a personal "voidarc" entry pointing at its own
      # templates repository. To add your own shortcut:
      #
      # registry.mine = {
      #   from = { id = "mine"; type = "indirect"; };
      #   to = { type = "github"; owner = "benrd1222"; repo = "flakes"; };
      # };

      settings = {
        # How many CPU cores a single derivation build may use (it becomes
        # $NIX_BUILD_CORES / `make -j`). 0 means "all cores". The original
        # pinned this to 6 for its author's CPU. Lower it if large builds
        # make the desktop unresponsive.
        cores = 0;

        # How many derivations may build at the same time. "auto" is one per
        # core. Total CPU load is roughly max-jobs x cores, so if you lower
        # one you may want to lower the other.
        max-jobs = "auto";

        # Users allowed to pass settings the daemon would otherwise refuse,
        # such as extra binary caches. devenv needs this to use its cache.
        # "@wheel" means every member of the wheel (sudo) group, so it follows
        # whatever username you set in user.nix. Trusted users are effectively
        # root as far as the Nix store is concerned, so keep the list short.
        trusted-users = ["root" "@wheel"];

        # Memory used to buffer downloads before they are written to the
        # store, in bytes (this is 500 MB; the default is 64 MB). A larger
        # buffer stops the "download buffer is full" warning on fast
        # connections.
        download-buffer-size = 524288000;

        experimental-features = [
          "nix-command"
          "flakes"
        ];
      };

      # Makes `<nixpkgs>` in old-style commands (nix-shell -p, the `nsh`
      # alias) resolve to the exact nixpkgs this system was built from,
      # rather than to a channel that does not exist on a flake system.
      nixPath = ["nixpkgs=${inputs.nixpkgs}"];

      optimise.automatic = true;

      gc = {
        automatic = true;
        dates = "daily";
        options = "--delete-older-than 5d";
      };
    };

    nixpkgs.config = {
      allowUnfree = true;
    };
  };
}
