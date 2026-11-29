{ ... }: {
  programs.vesktop = {
    enable = true;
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
  };
  programs.vesktop.vencord.settings = {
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
}
