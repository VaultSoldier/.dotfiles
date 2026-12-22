{ ... }: {
  programs.vesktop = {
    enable = true;
    # Vesktop/Vencord rewrite their settings.json files at runtime, replacing
    # the HM-managed symlinks with regular files; subsequent activations then
    # fail with "Existing file ... would be clobbered". Mutable mode merges
    # declarative settings into the live file at activation instead
    # (declarative values take precedence, app-only keys are preserved).
    mutableSettings = true;
    settings = {
      appBadge = false;
      arRPC = true;
      checkUpdates = true;
      customTitleBar = false;
      nativeTitleBar = true;
      minimizeToTray = true;
      autoStartMinimized = true;
      clickTrayToShowHide = true;
      tray = true;
      splashTheming = true;
      staticTitle = true;
      hardwareAcceleration = true;
      hardwareVideoAcceleration = true;
      hardwareVideoEncoding = true;
      discordBranch = "stable";
    };
    vencord = {
      mutableSettings = true;
      settings = {
        autoUpdate = true;
        autoUpdateNotification = false;
        notifyAboutUpdates = false;
        useQuickCss = true;
        plugins = {
          PictureInPicture = {
            enabled = true;
            loop = false;
          };
          SilentTyping = {
            enabled = true;
            showIcon = true;
            contextMenu = true;
            isEnabled = true;
          };
          FakeNitro.enabled = true;
          FixYoutubeEmbeds.enabled = true;
          YoutubeAdblock.enabled = true;
          SpotifyCrack.enabled = true;
          ReverseImageSearch.enabled = true;
          NoF1.enabled = true;
        };
      };
    };
  };
}
