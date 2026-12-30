# Self-hosted Nix binary cache (/nix/store as a signed binary cache).
{
  config,
  lib,
  ...
}:

let
  cfg = config.system.binaryCache;
  publicPort = 5000;
  internalPort = 5001;
in
{
  options.system.binaryCache = {
    enable = lib.mkEnableOption "self-hosted Nix binary cache (harmonia)";
  };

  config = lib.mkIf cfg.enable {
    services.harmonia = {
      cache = {
        enable = true;
        signKeyPaths = [ config.sops.secrets.nix_binary_cache_signing_key.path ];
        settings.bind = "127.0.0.1:${toString internalPort}";
      };
    };

    services.nginx = {
      enable = true;
      virtualHosts."nix-cache" = {
        listen = [
          {
            addr = "0.0.0.0";
            port = publicPort;
          }
          {
            addr = "[::]";
            port = publicPort;
          }
        ];
        locations."/".proxyPass = "http://127.0.0.1:${toString internalPort}";
        extraConfig = ''
          auth_basic "nix cache";
          auth_basic_user_file ${config.sops.secrets.nixbuild_cache_htpasswd.path};
          # NARs are large streams: no disk buffering, no size cap
          proxy_buffering off;
          client_max_body_size 0;
          proxy_read_timeout 300s;
        '';
      };
    };

    networking.firewall.allowedTCPPorts = [ publicPort ];
  };
}
