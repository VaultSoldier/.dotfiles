{ pkgs, lib, ... }:
{
  imports = [
    ./bitwarden.nix
    ./dolphin.nix
    ./kanata.nix
    ./neovim.nix
    ./podman.nix
    ./syncthing.nix
    ./termix.nix
    ./virt-manager.nix
  ];

  packages.bitwarden.enable = lib.mkDefault true;
  packages.virtualisation.enable = lib.mkDefault false;

  environment.systemPackages = with pkgs; [
    oh-my-posh
    zoxide # cd alternative
    eza # ls alternative
    ripgrep # faster grep alternative
    fd # fast alternative to find
    whois
    unzip
    unrar
    tealdeer
    wineWow64Packages.waylandFull
    ffmpeg
    ncdu # tui du

    # code
    terraform
    ansible
    dart
    clang
    gcc
    go
    nodejs
    sqlite
    python314
    uv
  ];

  programs.tmux.enable = true;
  programs.amnezia-vpn.enable = true;

  programs.winbox = {
    enable = true;
    package = pkgs.winbox4;
    openFirewall = true;
  };
  programs.throne = {
    enable = true;
    tunMode.enable = true;
  };
  programs.localsend = {
    enable = true;
    openFirewall = true;
  };
}
