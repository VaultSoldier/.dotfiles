{ inputs, lib, pkgs, ... }:
let
  hostname = "desktop";
in
{
  networking.hostName = hostname;
  environment.variables = {
    HOSTNAME = hostname;
  };

  services.syncthing = {
    key = "/run/secrets/syncthing_desktop_key";
    cert = "/run/secrets/syncthing_desktop_cert";
  };

  boot = {
    # mkDefault so system.eac can swap in the CachyOS-signed EAC kernel;
    # the non-eac specialisation falls back to this.
    kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;

    plymouth = {
      enable = true;
    };

    loader = {
      systemd-boot.enable = true;
      systemd-boot.windows."11" = {
        title = "Windows 11";
        efiDeviceHandle = "HD0b65535a1";
      };

      efi.canTouchEfiVariables = true;
      timeout = 0; # Hide the OS choice for bootloaders.
    };

    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "splash"
      "boot.shell_on_fail"
      "udev.log_priority=3"
      "rd.systemd.show_status=auto"
    ];
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  # WARN: DO NOT CHANGE!!!
  system.stateVersion = "25.05"; # Did you read the comment?
}
