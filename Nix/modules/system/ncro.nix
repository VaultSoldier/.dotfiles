# ncro (Nix Cache Route Optimizer): local proxy that races the configured
# binary caches and routes each narinfo/NAR request to the fastest one.
{
  config,
  inputs,
  ...
}:
{
  imports = [ inputs.ncro.nixosModules.default ];

  services.ncro = {
    enable = true;
    netrcFile = config.sops.secrets.nixbuild_cache_netrc.path;
    settings = {
      server.listen = "localhost:8080";

      upstreams = [
        {
          priority = 10;
          url = "http://192.168.11.127:5000"; # ct-nixbuild
          public_key = "nixbuild:mZ80oXSHMXJauejhRBulfZPLececsj2Vn0ejjP3T8TM=";
        }
        {
          priority = 20;
          url = "http://10.100.11.154:5000"; # ssk-nixbuild
          public_key = "nixbuild:mZ80oXSHMXJauejhRBulfZPLececsj2Vn0ejjP3T8TM=";
        }
        {
          priority = 30;
          url = "https://cache.lantian.pub/lantian";
          public_key = "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=";
        }
      ];

      fallback_cache = {
        enabled = true;
        url = "https://cache.nixos.org";
        public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
      };
    };
  };

  nix.settings.substituters = [ "http://localhost:8080" ];
}
