#   GRUB menu  ->  Plymouth splash (NixOS logo)  ->  Nord TTY / tuigreet login
{self, ...}: let
  theme = self.lib.theme;
  c = theme.roles;
in {
  flake.nixosModules.bootloader = {pkgs, ...}: let
    # nixpkgs has no packaged Nord GRUB theme, so this is a small text-only
    # one generated from the palette.
    nordGrubTheme = pkgs.writeTextDir "theme.txt" ''
      title-text: ""
      desktop-color: "${c.base}"
      terminal-font: "Unifont Regular 16"
      terminal-left: "10%"
      terminal-top: "10%"
      terminal-width: "80%"
      terminal-height: "80%"
      terminal-border: "0"

      + label {
        top = 18%
        left = 0
        width = 100%
        align = "center"
        text = "NixOS"
        color = "${c.accent}"
        font = "Unifont Regular 16"
      }

      + boot_menu {
        left = 25%
        top = 28%
        width = 50%
        height = 44%
        item_font = "Unifont Regular 16"
        item_color = "${c.subtext}"
        selected_item_color = "${c.accent}"
        item_height = 24
        item_padding = 4
        item_spacing = 10
        icon_width = 0
        icon_height = 0
        item_icon_space = 0
        scrollbar = false
      }

      + progress_bar {
        id = "__timeout__"
        left = 35%
        top = 78%
        width = 30%
        height = 14
        show_text = true
        font = "Unifont Regular 16"
        text = "@TIMEOUT_NOTIFICATION_MIDDLE@"
        text_color = "${c.text}"
        fg_color = "${c.orange}"
        bg_color = "${c.surface0}"
        border_color = "${c.surface2}"
      }

      + label {
        top = 92%
        left = 0
        width = 100%
        align = "center"
        text = "enter: boot    e: edit    c: command line"
        color = "${c.muted}"
        font = "Unifont Regular 16"
      }
    '';

    nordPlymouth = pkgs.nixos-bgrt-plymouth.overrideAttrs (old: {
      postFixup =
        (old.postFixup or "")
        + ''
          for f in $out/share/plymouth/themes/*/*.plymouth; do
            sed -i -E 's/^(BackgroundStartColor|BackgroundEndColor)=.*/\1=0x${theme.bare c.base}/' "$f"
          done
        '';
    });
  in {
    boot = {
      loader = {
        timeout = 2;
        efi = {
          canTouchEfiVariables = true;
        };
        grub = {
          efiSupport = true;
          device = "nodev";
          theme = nordGrubTheme;
          splashImage = null;
          backgroundColor = c.base;
        };
      };

      plymouth = {
        enable = true;
        theme = "nixos-bgrt";
        themePackages = [nordPlymouth];
      };

      # Quiet boot
      consoleLogLevel = 3;
      initrd.verbose = false;
      kernelParams = [
        "quiet"
        "splash"
        "udev.log_level=3"
        "systemd.show_status=auto"
      ];

      kernelPackages = pkgs.linuxPackages_latest;
    };
  };
}
