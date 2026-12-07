{...}: {
  flake.nixosModules.laptopConfiguration = {lib, ...}: {
    networking.hostName = "msibd";

    # Need to keep the same bootloader for now to not mess things up
    boot.loader.systemd-boot.enable = true;
    boot.loader.grub.enable = lib.mkForce false;

    boot.kernelParams = ["acpi_osi=!" ''acpi_osi="Windows 2009"''];
    boot.blacklistedKernelModules = ["nouveau"];

    system.stateVersion = lib.mkForce "26.05";

    features.git = {
      sshKey = "~/.ssh/id_ed25519";

      directoryConfigs = {
        "~/Projects/UM/" = {
          user.email = "benjad@umich.edu";
          core.sshCommand = "ssh -i ~/.ssh/id_ed25519_um -o IdentitiesOnly=yes";
        };
      };

      extraConfig = {pull.rebase = true;};
    };

    zramSwap.enable = true;
  };
}
