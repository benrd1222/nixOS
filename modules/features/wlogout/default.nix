# Full-screen power menu.
{
  inputs,
  self,
  moduleWithSystem,
  ...
}: let
  theme = self.lib.theme;
  c = theme.roles;
in {
  flake.nixosModules.wlogout = moduleWithSystem ({self', ...}: {
    environment.systemPackages = with self'.packages; [
      wlogout
    ];
  });
  perSystem = {pkgs, ...}: let
    icons = "${pkgs.wlogout}/share/wlogout/icons";
    style = pkgs.writeText "style.css" ''
      * {
        background-image: none;
        box-shadow: none;
        font-family: "${theme.font.mono}";
        font-size: 14px;
      }

      window {
        background-color: alpha(${c.crust}, 0.85);
      }

      button {
        color: ${c.text};
        background-color: ${c.surface0};
        border: 2px solid ${c.surface2};
        border-radius: 14px;
        margin: 12px;
        background-repeat: no-repeat;
        background-position: center;
        background-size: 25%;
        text-shadow: none;
      }

      button:focus,
      button:active,
      button:hover {
        color: ${c.base};
        background-color: ${c.accent};
        border-color: ${c.accent};
        outline-style: none;
      }

      #lock {
        background-image: image(url("${icons}/lock.png"));
      }

      #logout {
        background-image: image(url("${icons}/logout.png"));
      }

      #shutdown {
        background-image: image(url("${icons}/shutdown.png"));
      }

      #suspend {
        background-image: image(url("${icons}/suspend.png"));
      }

      #reboot {
        background-image: image(url("${icons}/reboot.png"));
      }
    '';
  in {
    packages.wlogout = inputs.wrappers.lib.wrapPackage ({...}: {
      inherit pkgs;
      package = pkgs.wlogout;
      flags = {
        "--css" = style;
        "--layout" = ./layout;
        "--buttons-per-row" = "5";
      };
    });
  };
}
