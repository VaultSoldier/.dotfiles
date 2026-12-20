{ ... }:
{
  imports = [
    ./configuration.nix
    ../../modules/system/server-defaults.nix
    ../../modules/system/sops.nix
    ../../modules/system/docker-stacks.nix
  ];
}
