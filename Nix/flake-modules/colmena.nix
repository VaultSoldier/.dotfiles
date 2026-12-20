{
  inputs,
  ...
}:
{
  flake.colmenaHive = inputs.colmena.lib.makeHive {
    meta = {
      nixpkgs = import inputs.nixpkgs {
        system = "x86_64-linux";
        overlays = [ ];
      };
      # make flake inputs available as `inputs` arg inside node modules (sops.nix etc.)
      specialArgs = { inherit inputs; };
    };

    ct-nixbuild =
      {
        name,
        nodes,
        pkgs,
        ...
      }:
      {
        deployment = {
          targetHost = "nixbuild";
          targetUser = "root";
        };
        imports = [ ../hosts/ct-nixbuild ];
      };

    ct-critical =
      {
        name,
        nodes,
        pkgs,
        ...
      }:
      {
        deployment = {
          targetHost = "critical";
          targetUser = "root";
        };
        imports = [ ../hosts/ct-critical ];
      };

    ct-gaming =
      {
        name,
        nodes,
        pkgs,
        ...
      }:
      {
        deployment = {
          targetHost = "gaming-ct";
          targetUser = "root";
        };
        imports = [ ../hosts/ct-gaming ];
      };

    ct-debprod =
      {
        name,
        nodes,
        pkgs,
        ...
      }:
      {
        deployment = {
          targetHost = "deb-production";
          targetUser = "root";
        };
        imports = [ ../hosts/ct-debprod ];
      };

    ssk-nixbuild =
      {
        name,
        nodes,
        pkgs,
        ...
      }:
      {
        deployment = {
          targetHost = "ssk-tf-nixos-build";
          targetUser = "root";
        };
        imports = [ ../hosts/ssk-nixbuild ];
      };
  };
}
