{ lib, config, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./configuration.nix
    ./nvidia.nix
  ];

  options.desktop.caelestia.enable = lib.mkEnableOption "Enable caelestia";

  config = {
    desktop.caelestia.enable = lib.mkDefault false;
    home-manager.users.vs.imports = [
      ./home-manager.nix
    ]
    ++ lib.optionals config.desktop.caelestia.enable [
      ../../modules/home-manager/caelestia.nix
      ./caelestia.nix
    ];
  };
}
