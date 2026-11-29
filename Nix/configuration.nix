{ pkgs, ... }:

{
  imports = [
    ./modules/general
    ./modules/system
    ./modules/stylix
    ./modules/games
    ./modules/desktop-environments
  ];

  nixpkgs.config.allowUnfree = true;
  hardware.enableAllFirmware = true;
  hardware.enableAllHardware = true;

  nix = {
    package = pkgs.lixPackageSets.stable.lix;
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
    settings.auto-optimise-store = true;
    settings.use-xdg-base-directories = true;
  };

  xdg.menus.enable = true;

  users.users.vs = {
    isNormalUser = true;
    description = "John";
    extraGroups = [
      "plugdev"
      "wheel"
      "adbuser"
      "kvm"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICFl6mK/MgyQ/PM1/JKllrjldJjYuN4BKPgMfcIb6wPR"
    ];
  };

  # system-wide zsh
  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;

  environment.variables = {
    ZDOTDIR = "$HOME/.config/zsh";
    WINEPREFIX = "$HOME/.local/share/wine";
  };

  programs.nano.enable = false;
  environment.systemPackages = with pkgs; [
    man-pages
    fwupd
    file
    git
    git-extras
    git-crypt
    gitleaks
    wget
    curl
  ];

  boot.kernelParams = [
    # fix for LANGTU LT75PRO-2.4G FN being always active
    "hid_apple.fnmode=2"
    "hid_apple.swap_fn_leftctrl=0"
  ];
}
