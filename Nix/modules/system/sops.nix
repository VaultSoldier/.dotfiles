{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
let
  # Define a group of sops secrets that are only materialized when `cond` holds.
  gatedSecrets = cond: names: lib.genAttrs names (_: lib.mkIf cond { });

  wgKeyPaths = {
    wg_full_key = "full";
    wg_alwayson_key = "alwayson";
    wg_work_key = "work";
  };
in
{
  imports = [ inputs.sops-nix.nixosModules.sops ];

  environment.systemPackages = with pkgs; [ sops ];

  sops.defaultSopsFile = ../../secrets/secrets.yaml;
  sops.defaultSopsFormat = "yaml";
  sops.age.keyFile = "/home/vs/.config/sops/age/keys.txt";

  # Materialize each secret only on hosts that actually consume it.
  # Custom-option gates use `?` so hosts that don't import the defining
  # module (e.g. CTs importing only sops.nix) still evaluate.
  sops.secrets = lib.mkMerge [
    (lib.mapAttrs (
      _name: yamlKey:
      lib.mkIf (config.system ? wg && config.system.wg.enable) {
        key = "wg_keys/${yamlKey}";
      }
    ) wgKeyPaths)

    (gatedSecrets config.services.syncthing.enable [
      "syncthing_desktop_key"
      "syncthing_desktop_cert"
      "syncthing_agentsmith_key"
      "syncthing_agentsmith_cert"
    ])

    {
      syncthing_gui_pass = lib.mkIf config.services.syncthing.enable {
        mode = "0440";
        owner = "vs";
        group = "users";
      };

      build_key =
        lib.mkIf
          (builtins.hasAttr "nix" config && config.nix ? distributedBuilds && config.nix.distributedBuilds)
          {
            mode = "0400";
            owner = "root";
            group = "root";
          };

      nix_binary_cache_signing_key =
        lib.mkIf (config.system ? binaryCache && config.system.binaryCache.enable)
          {
            sopsFile = ../../secrets/cache-signing.yaml;
          };

      nixbuild_cache_htpasswd =
        lib.mkIf (config.system ? binaryCache && config.system.binaryCache.enable)
          {
            sopsFile = ../../secrets/cache-signing.yaml;
            owner = "nginx";
            group = "nginx";
            mode = "0440";
          };
      nixbuild_cache_netrc = lib.mkIf ((config.services ? ncro) && config.services.ncro.enable) {
        sopsFile = ../../secrets/cache-signing.yaml;
      };

      bitwarden_master_password =
        lib.mkIf
          (
            builtins.hasAttr "packages" config
            && config.packages ? bitwarden
            && config.packages.bitwarden.enable
          )
          {
            mode = "0400";
            owner = "vs";
            group = "users";
          };
      bitwarden_master_password_ssk =
        lib.mkIf
          (
            builtins.hasAttr "packages" config
            && config.packages ? bitwarden
            && config.packages.bitwarden.enable
          )
          {
            mode = "0400";
            owner = "vs";
            group = "users";
          };

      # env-file for the vaultwarden docker stack on hosts running it
      docker-stack-vaultwarden-env = lib.mkIf (
        builtins.hasAttr "dockerStacks" config.services
        && builtins.hasAttr "vaultwarden" config.services.dockerStacks
      ) { };
    }
  ];
}
