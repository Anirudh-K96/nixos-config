# Vesktop / Vencord configuration.
{ ... }:

{
  programs.vesktop = {
    enable = true;
    # Package is already installed in packages.nix.
    package = null;

    # Keep settings writable so Vesktop/Vencord can update app state.
    mutableSettings = true;
    vencord.mutableSettings = true;

    settings = {
      discordBranch = "stable";
      minimizeToTray = true;
      arRPC = true;
      splashColor = "rgb(212, 213, 216)";
      splashBackground = "rgb(0, 0, 0)";
      hardwareAcceleration = true;
      hardwareVideoAcceleration = false;
      hardwareVideoEncoding = false;
      nativeTitleBar = false;
      staticTitle = false;
      enableMenu = false;
      enableShadow = true;
      enableRoundedCorners = true;
      enableSplashScreen = true;
      splashTheming = true;
      tray = true;
      clickTrayToShowHide = false;
      disableMinSize = false;
      disableSmoothScroll = false;
      enableTaskbarFlashing = false;
      openLinksWithElectron = false;
      autoStartMinimized = false;
      splashPixelated = false;
      webRTCIPHandlingPolicy = "default";
      appBadge = true;
      transparencyOption = "none";
    };

    vencord = {
      # Noctalia owns vesktop/themes/noctalia.theme.css; only declare used custom theme.
      themes.tokyo-night = ./tokyo-night.css;
      extraQuickCss = "https://raw.githubusercontent.com/Dyzean/Tokyo-Night/main/tokyo-night.theme.css";

      settings = {
        autoUpdate = true;
        autoUpdateNotification = true;
        useQuickCss = true;
        themeLinks = [ ];
        eagerPatches = false;
        enabledThemes = [ "tokyo-night.css" ];
        enableReactDevtools = false;
        frameless = false;
        transparent = false;
        winCtrlQ = false;
        disableMinSize = false;
        winNativeTitleBar = false;
        nativeTitleBar = false;
        disableBackgroundOptimization = true;
        windowsMaterial = "none";
        notifications = {
          timeout = 5000;
          position = "bottom-right";
          useNative = "not-focused";
          logLimit = 50;
        };
        uiElements = {
          chatBarButtons = { };
          messagePopoverButtons = { };
        };
        plugins = {
          BadgeAPI.enabled = true;
          CallTimer.enabled = true;
          CommandsAPI.enabled = true;
          CrashHandler.enabled = true;
          DisableDeepLinks.enabled = true;
          FakeNitro = {
            enabled = true;
            transformEmojis = true;
            transformStickers = true;
            enableStreamQualityBypass = true;
            enableStickerBypass = true;
            enableEmojiBypass = true;
          };
          MessageAccessoriesAPI.enabled = true;
          MessageEventsAPI.enabled = true;
          NoTrack = {
            enabled = true;
            disableAnalytics = true;
          };
          ReadAllNotificationsButton.enabled = true;
          ServerListAPI.enabled = true;
          Settings = {
            enabled = true;
            settingsLocation = "aboveNitro";
          };
          SupportHelper.enabled = true;
          UserSettingsAPI.enabled = true;
          WebContextMenus.enabled = true;
          WebKeybinds.enabled = true;
          WebScreenShareFixes.enabled = true;
        };
      };
    };
  };
}
