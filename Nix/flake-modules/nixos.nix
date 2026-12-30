{
  inputs,
  ...
}:
let
  system = "x86_64-linux";
  commonModules = [
    ../configuration.nix
    ../modules/home-manager/nixos.nix
  ];
in
{
  flake.nixosConfigurations.desktop = inputs.nixpkgs.lib.nixosSystem {
    inherit system;
    specialArgs = { inherit inputs; };
    modules = [
      {
        desktop = {
          plasma6.enable = true;
          hyprland.enable = true;
          caelestia.enable = true;
        };
        packages = {
          virtualisation.enable = false;
        };
        games = {
          osu.enable = true;
        };
        system = {
          flatpak.enable = true;
          wg.enable = false;
          eac.enable = true;
          ssh.enable = true;
        };
      }
      ../hosts/desktop
      ../modules/hardware/nvidia.nix
      ../modules/hardware/fifine-am8.nix
      ../modules/hardware/madcatz-rat6.nix
    ]
    ++ commonModules;
  };

  flake.nixosConfigurations.agentsmith = inputs.nixpkgs.lib.nixosSystem {
    inherit system;
    specialArgs = { inherit inputs; };
    modules = [
      {
        desktop = {
          plasma6.enable = false;
          hyprland.enable = true;
          caelestia.enable = true;
        };
        games = {
          steam.enable = true;
          prismlauncher.enable = false;
          osu.enable = false;
          lutris.enable = false;
        };
        system = {
          wg.enable = true;
          ssh.enable = true;
          power_management.enable = true;
          flatpak.enable = true;
        };
      }
      ../hosts/agentsmith
      ../modules/hardware/intel.nix
    ]
    ++ commonModules;
  };
}
