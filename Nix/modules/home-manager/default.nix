{ config, pkgs, ... }:
{
  imports = [
    ./mimeapps.nix
    ./plasma-manager.nix
    ./btop.nix
    ./git.nix
    ./fzf.nix
    ./zen-browser.nix
    ./vesktop.nix
    ./spicetify.nix
    ./artcraft.nix
    ./wayvnc.nix
    ./hypr-plugins.nix
  ];

  home.username = "vs";
  home.homeDirectory = "/home/vs";
  xdg.enable = true;
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry-curses;
  };

  home.packages = with pkgs; [
    devenv
    kitty
    chromium
    nextcloud-talk-desktop
    telegram-desktop
    kdePackages.gwenview
    mpv
    easyeffects
    obsidian
    (onlyoffice-desktopeditors.override {
      extraFontPackages = [
        corefonts
        vista-fonts
      ];
    })
    nextcloud-client
    qbittorrent
    yt-dlp
    rustdesk-flutter
    virt-viewer # spice viewer
    dbeaver-bin
    sqlitebrowser
    android-tools
    open-scq30 # soundcore headphones
    fastfetch
    gnupg
    pi-coding-agent
    stow
    trash-cli
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # "Nix".source = ../../../Nix;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/vs/etc/profile.d/hm-session-vars.sh

  # INFO: pam_kwallet5 only auto-unlocks a wallet named exactly "kdewallet"
  xdg.configFile."kwalletrc" = {
    force = true;
    text = ''
      [Wallet]
      Default Wallet=kdewallet
      First Use=false
      Close When Idle=false
    '';
  };

  # INFO: stop .gtkrc rewrites
  xdg.configFile."kded5rc" = {
    force = true;
    text = ''
      [Module-device_automounter]
      autoload=false

      [Module-gtkconfig]
      autoload=false
    '';
  };

  xdg.configFile."autostart/bitwarden.desktop" = {
    force = true;
    source = "${pkgs.bitwarden-desktop}/share/applications/bitwarden.desktop";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
