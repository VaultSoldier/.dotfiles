# Devenv module: Bitwarden accounts + the ansible-vault password taken from one
# of them. One bw profile = one server + one logged-in account (bw refuses server
# changes after login), so each account is a separate instance with its own
# `bw-<name>` binary, CLI profile and session cache.
#
# Project wiring (devenv.local.nix stays gitignored):
#   imports = [ /home/vs/.dotfiles/Nix/devenv/bw-vault.nix ];
#   bwVault.instances.ssk.bw = { server = ...; email = ...; passwordFile = ...; };
#   bwVault.ansible = { instance = "ssk"; item = "ansible vaults"; };
{
  pkgs,
  lib,
  config,
  ...
}:
let
  mkBw =
    name: inst:
    let
      cfg = inst.bw;
      # Overridable variables: BW_<NAME>_SERVER, BW_<NAME>_EMAIL, ...
      prefix = "BW_" + lib.toUpper (lib.replaceStrings [ "-" ] [ "_" ] name);
    in
    pkgs.writeShellScriptBin "bw-${name}" ''
      set -euo pipefail

      BW=${pkgs.bitwarden-cli}/bin/bw
      SERVER="''${${prefix}_SERVER:-${cfg.server}}"
      PASSWORD_FILE="''${${prefix}_PASSWORD_FILE:-${cfg.passwordFile}}"
      EMAIL="''${${prefix}_EMAIL:-${cfg.email}}"
      PROFILE="''${${prefix}_PROFILE:-${cfg.profile}}"
      CACHE_DIR="/run/user/$(id -u)/${cfg.cacheName}"
      CACHE_TTL=$((7 * 24 * 60 * 60))

      err() { echo "bw-${name}: $*" >&2; }

      # bw profile: the CLI dir is $XDG_CONFIG_HOME/Bitwarden CLI.
      mkdir -p "$PROFILE"
      chmod 700 "$PROFILE"
      export XDG_CONFIG_HOME="$PROFILE"

      # A bw call costs ~1.5s, so the profile's server is checked by reading
      # data.json (base url) instead of calling bw. "configured" means a base url
      # is stored: `bw login --check` alone creates an empty data.json.
      profile_configured() {
        grep -q -- '"base"' "$PROFILE/Bitwarden CLI/data.json" 2>/dev/null
      }

      profile_server_ok() {
        local pat='"base"[[:space:]]*:[[:space:]]*"'
        grep -q -- "$pat$SERVER\"" "$PROFILE/Bitwarden CLI/data.json" 2>/dev/null
      }

      pin_server() { "$BW" config server "$SERVER" >/dev/null; }

      ensure_session() {
        if [ -f "$CACHE_DIR/session.key" ] && [ -f "$CACHE_DIR/timestamp" ] &&
          [ $(( $(date +%s) - $(cat "$CACHE_DIR/timestamp") )) -lt "$CACHE_TTL" ] &&
          profile_server_ok; then
          BW_SESSION="$(cat "$CACHE_DIR/session.key")"
          export BW_SESSION
          "$BW" unlock --check >/dev/null 2>&1 && return 0
        fi
        if profile_configured && ! profile_server_ok; then
          err "profile $PROFILE points to another server, run: bw-${name} logout"
          return 1
        fi
        if [ ! -r "$PASSWORD_FILE" ]; then
          err "cannot read $PASSWORD_FILE (sops secret, needs nixos-rebuild switch)"
          return 1
        fi
        if ! BW_SESSION="$("$BW" unlock --passwordfile "$PASSWORD_FILE" --raw 2>/dev/null)"; then
          err "unlock failed (profile $PROFILE)"
          return 1
        fi
        mkdir -p "$CACHE_DIR"
        chmod 700 "$CACHE_DIR"
        printf '%s' "$BW_SESSION" >"$CACHE_DIR/session.key"
        date +%s >"$CACHE_DIR/timestamp"
        chmod 600 "$CACHE_DIR/session.key" "$CACHE_DIR/timestamp"
        export BW_SESSION
      }

      case "''${1:-}" in
        logout | config | serve)
          exec "$BW" "$@"
          ;;

        # ensure: keep the cached session, otherwise log in from the password file.
        ensure)
          if ensure_session >/dev/null 2>&1; then
            exit 0
          fi
          if "$BW" login --check >/dev/null 2>&1; then
            if profile_configured && ! profile_server_ok; then
              err "profile $PROFILE points to another server, run: bw-${name} logout"
            else
              err "logged in, but unlock failed"
            fi
            exit 1
          fi
          # No account yet: the server can still be set, bw forbids it later.
          if [ ! -r "$PASSWORD_FILE" ]; then
            err "cannot read $PASSWORD_FILE (sops secret, needs nixos-rebuild switch)"
            exit 1
          fi
          err "no account in $PROFILE, logging in from $PASSWORD_FILE"
          pin_server
          "$BW" login "$EMAIL" --passwordfile "$PASSWORD_FILE" --quiet
          rm -f "$CACHE_DIR/session.key" "$CACHE_DIR/timestamp"
          ensure_session
          ;;

        login)
          shift
          EXTRA=()
          for a in "$@"; do
            case "$a" in
              -*) EXTRA+=("$a") ;;
              *) EMAIL="$a" ;;
            esac
          done
          if "$BW" login --check >/dev/null 2>&1; then
            err "already logged in (profile $PROFILE), run: bw-${name} logout"
            exit 0
          fi
          pin_server
          "$BW" login "$EMAIL" --passwordfile "$PASSWORD_FILE" --quiet "''${EXTRA[@]}"
          rm -rf "$CACHE_DIR"
          err "logged in as $EMAIL (profile $PROFILE)"
          ;;

        session)
          ensure_session || exit 1
          printf '%s\n' "$BW_SESSION"
          ;;

        *)
          ensure_session || exit 1
          exec "$BW" "$@"
          ;;
      esac
    '';

  instDrvs = lib.mapAttrs (n: inst: mkBw n inst) config.bwVault.instances;

  ansibleInstance = config.bwVault.ansible.instance;

  # ansible runs this script and takes its stdout as the vault password
  # (ANSIBLE_VAULT_PASSWORD_FILE is a path, not the password itself).
  ansible-vault-password = pkgs.writeShellScriptBin "ansible-vault-password" ''
    set -euo pipefail
    exec ${lib.getExe instDrvs.${ansibleInstance}} get password "${config.bwVault.ansible.item}"
  '';

  loginHints = lib.concatMapStringsSep "\n" (
    n:
    let
      inst = config.bwVault.instances.${n};
    in
    ''
      if ! bw-${n} ensure >/dev/null 2>&1; then
        echo "bw-${n}: ${inst.bw.server} unavailable - check ${inst.bw.passwordFile}" >&2
      fi
    ''
  ) (builtins.attrNames config.bwVault.instances);
in
{
  options.bwVault = {
    instances = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule (
          { name, ... }:
          {
            options.bw = {
              server = lib.mkOption {
                type = lib.types.str;
                example = "https://vw.ssk-yamal.ru";
                description = "Bitwarden/Vaultwarden server of this account.";
              };
              email = lib.mkOption {
                type = lib.types.str;
                example = "user@example.com";
                description = "Account used for automatic login.";
              };
              passwordFile = lib.mkOption {
                type = lib.types.str;
                example = "/run/secrets/bitwarden_master_password_ssk";
                description = "File with the master password (NixOS sops secret).";
              };
              profile = lib.mkOption {
                type = lib.types.str;
                default = "$HOME/.config/bitwarden-${name}";
                description = "XDG_CONFIG_HOME for this account; the bw dir is <profile>/Bitwarden CLI. $HOME expands at runtime.";
              };
              cacheName = lib.mkOption {
                type = lib.types.str;
                default = "bitwarden-${name}";
                description = "Session cache dir: /run/user/<uid>/<cacheName>.";
              };
            };
          }
        )
      );
      default = { };
      example = {
        ssk.bw = {
          server = "https://vw.ssk-yamal.ru";
          email = "d.lebedev@ssk-yamal.ru";
          passwordFile = "/run/secrets/bitwarden_master_password_ssk";
        };
      };
      description = "Bitwarden accounts; each one gets a bw-<name> binary.";
    };

    ansible = {
      instance = lib.mkOption {
        type = with lib.types; nullOr str;
        default = null;
        description = "Instance providing ANSIBLE_VAULT_PASSWORD_FILE (null = leave unset).";
      };
      item = lib.mkOption {
        type = lib.types.str;
        default = "ansible vaults";
        description = "Vault item holding the ansible-vault password.";
      };
    };

    autoLogin = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Run bw-<name> ensure for every instance when entering the devshell.";
    };
  };

  config = {
    packages = [
      pkgs.bitwarden-cli
    ]
    ++ builtins.attrValues instDrvs
    ++ lib.optional (ansibleInstance != null) ansible-vault-password;

    env.ANSIBLE_VAULT_PASSWORD_FILE = lib.mkIf (ansibleInstance != null) (
      lib.getExe ansible-vault-password
    );

    enterShell = lib.mkIf config.bwVault.autoLogin loginHints;
  };
}
