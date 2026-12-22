{ inputs, ... }:
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  config = {
    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    home-manager.extraSpecialArgs = { inherit inputs; };
    home-manager.backupFileExtension = null;
    home-manager.users.vs.imports = [ ./default.nix ];
  };
}
