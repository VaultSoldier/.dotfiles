{
  pkgs,
  lib,
  config,
  ...
}:
{
  options.packages.bitwarden.enable = lib.mkEnableOption "Bitwarden";

  config = lib.mkIf config.packages.bitwarden.enable {
    environment.systemPackages = with pkgs; [
      bitwarden-cli
      bitwarden-desktop
    ];

    environment.sessionVariables.SSH_AUTH_SOCK = "$HOME/.bitwarden-ssh-agent.sock";
  };
}
