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
  sops.secrets = lib.mkMerge [
    (lib.mapAttrs (
      _name: yamlKey:
      lib.mkIf config.system.wg.enable {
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

      build_key = lib.mkIf config.nix.distributedBuilds {
        mode = "0400";
        owner = "root";
        group = "root";
      };

      bitwarden_master_password = lib.mkIf config.packages.bitwarden.enable {
        mode = "0400";
        owner = "vs";
        group = "users";
      };
      bitwarden_master_password_ssk = lib.mkIf config.packages.bitwarden.enable {
        mode = "0400";
        owner = "vs";
        group = "users";
      };
    }
  ];
}
