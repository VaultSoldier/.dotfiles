# Serve this host's /nix/store as a signed binary cache (harmonia).
{
  config,
  lib,
  ...
}:
let
  cfg = config.system.binaryCache;
  port = 5000;
in
{
  options.system.binaryCache = {
    enable = lib.mkEnableOption "harmonia binary cache server on this host";
  };

  config = lib.mkIf cfg.enable {
    services.harmonia = {
      cache = {
        enable = true;
        signKeyPaths = [ config.sops.secrets.nix_binary_cache_signing_key.path ];
        settings.bind = "[::]:${toString port}";
      };
    };

    networking.firewall.allowedTCPPorts = [ port ];
  };
}
