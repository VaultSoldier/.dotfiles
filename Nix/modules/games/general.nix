{
  pkgs,
  lib,
  config,
  ...
}:
{
  options.games = {
    egs.enable = lib.mkEnableOption "Enable Epic Games Launcher";
    prismlauncher.enable = lib.mkEnableOption "Enable prismlauncher";
    lutris.enable = lib.mkEnableOption "Enable Lutris";
    osu.enable = lib.mkEnableOption "Enable osu-lazer";
    rpcs3.enable = lib.mkEnableOption "Enable rpcs3";
  };

  config = {
    environment.systemPackages =
      with pkgs;
      lib.concatLists [
        (lib.optionals config.games.egs.enable [ epic-games-launcher ])
        (lib.optionals config.games.prismlauncher.enable [ prismlauncher ])
        (lib.optionals config.games.lutris.enable [ lutris ])
        (lib.optionals config.games.osu.enable [ osu-lazer ])
        (lib.optionals config.games.rpcs3.enable [ rpcs3 ])
      ];
  };
}
