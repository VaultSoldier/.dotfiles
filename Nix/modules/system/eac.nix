{
  inputs,
  lib,
  config,
  ...
}:
let
  cfg = config.system.eac;
in
{
  options.system.eac = {
    enable = lib.mkEnableOption ''
      the CachyOS-signed EAC kernel (Easy Anti-Cheat Linux v2) as the default
      boot, with a "non-eac" specialisation on the regular kernel.
      Requires x86_64 UEFI with Secure Boot, TPM 2.0 and IOMMU enabled,
      systemd-boot, and the CachyOS CA enrolled in the firmware's db
      (see https://wiki.cachyos.org/configuration/easy_anti_cheat/).
    '';
  };

  config = lib.mkIf cfg.enable {
    imports = [
      inputs.cachyos.nixosModules.cachyos-eac
      inputs.cachyos.nixosModules.epic-eac
    ];

    nixpkgs.overlays = [ inputs.cachyos.overlays.pinned ];

    # Default boot: CachyOS-signed EAC kernel + signed systemd-boot +
    # Epic EAC service compatibility.
    cachyos-eac.enable = true;
    services.epic-eac.enable = true;

    # Fallback boot on the regular kernel (set boot.kernelPackages to
    # mkDefault in the host config so this resolves back to it).
    specialisation.non-eac.configuration = {
      cachyos-eac.enable = false;
      services.epic-eac.enable = false;
    };
  };
}