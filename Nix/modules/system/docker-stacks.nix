# Declarative docker-compose stacks.
#
# Each stack's directory (compose file + static config) is linked into
# /etc/docker-stacks/<name>/ and brought up with a systemd oneshot after
# docker.service and the network are online (`docker compose up -d`).
#
# Relative host paths inside a compose file (./data etc.) resolve against
# --project-directory /var/lib/docker-stacks/<name>, so compose files can be
# kept as-is while all writable state lives under /var/lib. Docker creates
# missing bind-source dirs automatically; list them in `dataDirs` only if
# something must exist before `up`.
#
# Secrets: put them in an sops secret (or any root-readable file) and point
# `envFile` at it; compose interpolates ${VAR} from --env-file at parse time.
{ config, lib, pkgs, ... }:

let
  cfg = config.services.dockerStacks;

  stackDir = name: "/var/lib/docker-stacks/${name}";

  mkService = name: stack: {
    description = "docker stack ${name}";
    after = [ "docker.service" "network-online.target" ];
    wants = [ "network-online.target" ];
    requires = [ "docker.service" ];
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.docker pkgs.docker-compose ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    preStart = lib.concatMapStringsSep "\n" (d: "mkdir -p '${d}'") stack.dataDirs;
    script = ''
      ${pkgs.docker-compose}/bin/docker-compose \
        --project-directory '${stackDir name}' \
        ${lib.optionalString (stack.envFile != null) "--env-file '${stack.envFile}'"} \
        -f '${config.environment.etc."docker-stacks/${name}".source}/docker-compose.yml' \
        up -d --remove-orphans
    '';
  };
in
{
  options.services.dockerStacks = lib.mkOption {
    default = { };
    description = "docker-compose stacks managed by systemd oneshot units";
    type = lib.types.attrsOf (lib.types.submodule {
      options = {
        source = lib.mkOption {
          type = lib.types.path;
          description = "directory containing docker-compose.yml";
        };
        envFile = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          default = null;
          description = "env file for compose interpolation (e.g. an sops secret path)";
        };
        dataDirs = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = "directories to create before compose up";
        };
      };
    });
  };

  config = {
    systemd.services = lib.mapAttrs' (name: stack:
      lib.nameValuePair "docker-stack-${name}" (mkService name stack)
    ) cfg;

    environment.etc = lib.mapAttrs' (name: stack:
      lib.nameValuePair "docker-stacks/${name}" { source = stack.source; }
    ) cfg;
  };
}