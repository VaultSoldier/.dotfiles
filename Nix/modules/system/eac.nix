{
  inputs,
  lib,
  config,
  ...
}:
{
  imports = [
    inputs.cachyos.nixosModules.cachyos-eac
    inputs.cachyos.nixosModules.epic-eac
  ];

  options.system.eac = {
    enable = lib.mkEnableOption ''
      CachyOS-signed EAC kernel (Easy Anti-Cheat Linux v2) as the default
      boot, with a "non-eac" specialisation on the regular kernel.
      Requires x86_64 UEFI with Secure Boot, TPM 2.0 and IOMMU enabled,
      systemd-boot, and the CachyOS CA enrolled in the firmware's db
      (see https://wiki.cachyos.org/configuration/easy_anti_cheat/).
    '';
  };

  config = lib.mkIf config.system.eac.enable {
    nixpkgs.overlays = [ inputs.cachyos.overlays.pinned ];

    # Keep nixpkgs' own lsm= kernel parameter (from security.lsm) in sync
    # with what the EAC kernel needs, so the cachyos-eac module's lsm=
    # parameter is a superset regardless of how the kernel merges duplicates.
    security.lsm = lib.mkForce [
      "landlock"
      "lockdown"
      "yama"
      "integrity"
      "bpf"
    ];

    cachyos-eac.enable = true;
    services.epic-eac.enable = true;

    specialisation.non-eac.configuration = {
      system.eac.enable = lib.mkForce false;
    };
  };
}
