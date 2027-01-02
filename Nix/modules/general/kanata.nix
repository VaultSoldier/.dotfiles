{
  inputs,
  lib,
  config,
  pkgs,
  ...
}:
let
  kanataTcpPort = 10000;
in
{
  imports = with inputs; [
    kanata-switcher.nixosModules.default
  ];

  config = {
    environment.systemPackages = with pkgs; [ kanata ];

    # Enable the uinput module
    boot.kernelModules = [ "uinput" ];

    # Enable uinput
    hardware.uinput.enable = true;

    # Set up udev rules for uinput
    services.udev.extraRules = ''
      KERNEL=="uinput", MODE="0660", GROUP="uinput", OPTIONS+="static_node=uinput"
    '';

    # Ensure the uinput group exists
    users.groups.uinput = { };

    # Add the Kanata service user to necessary groups
    systemd.services.kanata-internalKeyboard.serviceConfig = {
      SupplementaryGroups = [
        "input"
        "uinput"
      ];
    };

    services.kanata = {
      enable = true;
      keyboards = {
        internalKeyboard = {
          devices = [ ];
          extraDefCfg = "process-unmapped-keys yes";
          # Expose kanata's TCP server on localhost for kanata-switcher.
          port = kanataTcpPort;
          config = ''
            (defvar
             tap-time 200
             hold-time 200
             rapid-tap-time 160
             rapid-hold-time 140
            )

            (defsrc
             caps d h j k l
             lalt lmet
             1 2 3 4 5 6 7 8 9 0 - =
            )

            (defalias
             caps (tap-hold $tap-time $hold-time (unmod (lsft rsft) esc) (layer-toggle arrow))
             del del

             lalt (tap-hold-press $rapid-tap-time $rapid-hold-time
                    (tap-dance $tap-time (lalt (multi lalt (layer-toggle fnrow) caps)))
                    lalt)
             lmet (tap-hold-press $rapid-tap-time $rapid-hold-time
                    (tap-dance $tap-time (lmet (multi lmet (layer-toggle fnrow) caps)))
                    lmet)
            )

            ;; (defoverridesv2 <input> <output> <without-mods> <excluded-layers>)*
            ;; Shift+Esc -> Shift+Grave (~), but only while no CTRL is held:
            ;; Ctrl+Shift+Esc must pass through as real ESC.
            (defoverridesv2
             (lsft esc) (lsft grv) (lctl rctl) ()
             (lsft grv) (lsft grv) () ()
            )

            (deflayer base
             @caps d h j k l
             @lalt @lmet
             1 2 3 4 5 6 7 8 9 0 - =
            )

            (deflayer arrow
             _ @del left down up right
             _ _
             _ _ _ _ _ _ _ _ _ _ _ _
            )

            (deflayer fnrow
             _ _ _ _ _ _
             _ _
             f1 f2 f3 f4 f5 f6 f7 f8 f9 f10 f11 f12
            )

            ;; Game layer.
            (deflayer game
             caps d h j k l
             @lalt @lmet
             1 2 3 4 5 6 7 8 9 0 - =
            )
          '';
        };
      };
    };

    services.kanata-switcher =
      lib.mkIf (config.desktop.hyprland.enable || config.desktop.plasma6.enable)
        {
          enable = true;
          kanataPort = kanataTcpPort;
          settings = [
            { default = "base"; }
            {
              class = "^steam_app_|^steam_proton$";
              layer = "game";
            }
            {
              class = "(?i)\\.exe$";
              layer = "game";
            }
            # { class = "kitty|alacritty|com.mitchellh.ghostty|wezterm"; layer = "terminal"; }
            # { class = "^firefox$"; layer = "browser"; }
            # { on_native_terminal = "tty"; }
          ];
        };
  };
}
