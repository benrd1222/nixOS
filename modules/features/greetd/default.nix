# Login screen: greetd + tuigreet, started straight into a Niri session.
{...}: {
  flake.nixosModules.greetd = {
    pkgs,
    lib,
    ...
  }: {
    services.greetd = {
      enable = true;
      settings.default_session = {
        user = "greeter";
        command = lib.concatStringsSep " " [
          (lib.getExe pkgs.tuigreet)
          "--time"
          "--remember"
          "--asterisks"
          "--greeting 'NixOS'"
          "--cmd niri-session"
          "--theme 'border=yellow;text=white;prompt=green;time=yellow;action=magenta;button=yellow;container=black;input=white'"
        ];
      };
    };

    systemd.services.greetd.serviceConfig = {
      Type = "idle";
      StandardInput = "tty";
      StandardOutput = "tty";
      StandardError = "journal";
      TTYReset = true;
      TTYVHangup = true;
      TTYVTDisallocate = true;
    };
  };
}
