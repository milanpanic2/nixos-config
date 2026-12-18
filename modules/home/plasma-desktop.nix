{
  config,
  lib,
  pkgs,
  ...
}:

# Reusable KDE Plasma 6 desktop look: a single top panel, fonts, cursor, and one
# HiDPI knob (desktop.scale). Pure home-manager + plasma-manager.
# overrideConfig is OFF: plasma-manager asserts the settings declared here,
# so fully reproducible from this flake. Flip back to true to reclaim that.
# Display scale is the one exception — Plasma keeps it per-monitor.
let
  cfg = config.desktop;
in
{
  options.desktop.scale = lib.mkOption {
    type = lib.types.numbers.positive;
    default = 1.0;
    example = 2.0;
    description = ''
      Wayland display scale, applied to every connected output on first login
      (and whenever this value changes) via kscreen-doctor. It only SEEDS the
      scale — the System Settings slider still works and its value sticks across
      rebuilds, so you can tune live without the flake fighting you. 2.0 for a 4K
      panel, 1.5 for fractional, 1.0 for regular DPI.
    '';
  };

  config.programs.plasma = {
    enable = true;
    overrideConfig = false;

    workspace.lookAndFeel = "org.kde.breezedark.desktop";
    workspace.colorScheme = "BreezeDark";

    workspace.cursor = {
      theme = "breeze_cursors";
      size = 24;
    };

    workspace.wallpaper =
      "${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers/DarkestHour";

    kscreenlocker.appearance.wallpaper =
      "${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers/DarkestHour";

    fonts =
      let
        sans = size: {
          family = cfg.fonts.sans;
          pointSize = size;
        };
        mono = size: {
          family = cfg.fonts.mono;
          pointSize = size;
        };
      in
      {
        general = sans cfg.fonts.sizes.ui;
        small = sans cfg.fonts.sizes.small;
        toolbar = sans cfg.fonts.sizes.small;
        menu = sans cfg.fonts.sizes.small;
        windowTitle = sans cfg.fonts.sizes.ui;
        fixedWidth = mono cfg.fonts.sizes.ui;
      };

    # Four virtual desktops in a single row.
    kwin.virtualDesktops = {
      number = 4;
      rows = 1;
    };

    # Move the Overview hot corner off the default top-left (where it fires by
    # accident) to the top-right corner. Edge enum: 0=Top, 1=TopRight, 2=Right,
    # 3=BottomRight, 4=Bottom, 5=BottomLeft, 6=Left, 7=TopLeft, 9=ElectricNone.
    # The ElectricBorders keys keep edge-push desktop switching / tiling off.
    configFile.kwinrc = {
      "Effect-overview".BorderActivate = 1;
      "Effect-overview".BorderActivateAll = 9;
      ElectricBorders = {
        Top = "None";
        TopRight = "None";
        Right = "None";
        BottomRight = "None";
        Bottom = "None";
        BottomLeft = "None";
        Left = "None";
        TopLeft = "None";
      };
      # Slim window frame: no side/bottom borders and small titlebar buttons.
      "org.kde.kdecoration2" = {
        BorderSize = "None";
        BorderSizeAuto = false;
      };
    };

    # Breeze titlebar button size. Smaller buttons let the titlebar shrink to
    # the window-title font height instead of being padded out by big buttons.
    configFile.breezerc."Windeco".ButtonSize = "ButtonSmall";

    # Konsole tab bar config.
    configFile.konsolerc.TabBar = {
      # No per-tab "×" and no "+" new-tab button — close with middle-click
      # instead. CloseTabButton is an ENUM, not a bool: Konsole reads it as
      # KonsoleSettings::closeTabButton() and does setTabsClosable(value == 0),
      # where 0=OnEachTab (default), 1=OnTabBar, 2=None. KConfig stores enums by
      # their choice NAME (like TabBarVisibility=AlwaysShowTabBar). Writing the
      # bool `false` is not a valid choice, so KConfig silently falls back to the
      # default OnEachTab — which is exactly why the × kept coming back. "None"
      # is the value that makes setTabsClosable(false), removing the × entirely.
      CloseTabButton = "None";
      NewTabButton = false;
      CloseTabOnMiddleMouseButton = true;
      TabBarVisibility = "AlwaysShowTabBar";
      ExpandTabWidth = false;
      TabBarUseUserStyleSheet = true;
      TabBarUserStyleSheetFile = "${config.xdg.configHome}/konsole/tabbar.qss";
    };

    panels = [
      {
        location = "top";
        height = 32;
        widgets = [
          "org.kde.plasma.kickoff"
          {
            name = "org.kde.plasma.icontasks";
            config.General = {
              # Show open windows from every virtual desktop, not just the
              # current one. Clicking a window that lives on another desktop
              # switches to that desktop automatically.
              showOnlyCurrentDesktop = false;
              showOnlyCurrentActivity = true;
              showOnlyCurrentScreen = false;
              # 0 = cycle, 1 = show previews/tooltips, 2 = textual list.
              groupedTaskVisualization = 1;
            };
          }
          "org.kde.plasma.panelspacer"
          "org.kde.plasma.pager"
          "org.kde.plasma.systemtray"
          "org.kde.plasma.digitalclock"
        ];
      }
    ];

    # Seed desktop.scale onto every enabled output. run-once (runAlways = false):
    # applies on a fresh machine and re-applies when desktop.scale changes, but
    # leaves manual Settings-slider changes alone in between.
    startup.startupScript."seed-display-scale" = {
      text = ''
        for out in $(kscreen-doctor --json 2>/dev/null \
          | ${pkgs.jq}/bin/jq -r '.outputs[] | select(.enabled) | .name'); do
          kscreen-doctor "output.$out.scale.${toString cfg.scale}" 2>/dev/null || true
        done
      '';
      runAlways = false;
    };
  };

  # Konsole profile.
  config.programs.konsole = {
    enable = true;
    defaultProfile = "Main";
    profiles.Main = {
      font = {
        name = cfg.fonts.mono;
        size = cfg.fonts.sizes.terminal;
      };
    };
  };

  # Stylesheet that clearly separates Konsole tabs. Konsole reads this file and
  # calls setStyleSheet() on the TabbedViewContainer when TabBarUseUserStyleSheet
  # is on (ViewContainer.cpp), so these QTabBar::tab rules do take effect — the
  # previous version was just too low-contrast (a palette(mid) border on a
  # palette(window) tab) to be visibly different from Breeze's default. This uses
  # a gap between tabs plus a solid highlighted + bold selected tab so each tab
  # is unmistakably its own pill. No QTabBar::close-button rule is needed: the ×
  # is gone because CloseTabButton=None disables setTabsClosable upstream.
  config.xdg.configFile."konsole/tabbar.qss".text = ''
    QTabBar::tab {
      border: 1px solid palette(dark);
      border-radius: 4px;
      padding: 4px 16px;
      margin: 3px 4px;
      background: palette(window);
      color: palette(text);
    }
    QTabBar::tab:selected {
      border: 1px solid palette(highlight);
      background: palette(highlight);
      color: palette(highlighted-text);
      font-weight: bold;
    }
    QTabBar::tab:!selected:hover {
      border: 1px solid palette(highlight);
      background: palette(midlight);
    }
  '';

  # KF6 toolbar visibility lives exclusively in the Qt binary window state blob.
  # Neither KConfig Hidden=true nor kxmlgui overrides work. The State= value
  # below is the original blob from konsolestaterc with the visible byte for
  # mainToolBar (offset 200) and sessionToolbar (offset 249) flipped 01→00.
  config.home.file.".local/state/konsolestaterc".text = ''
    [MainWindow]
    State=AAAA/wAAAAD9AAAAAQAAAAAAAAAAAAAAAPwCAAAAAvsAAAAcAFMAUwBIAE0AYQBuAGEAZwBlAHIARABvAGMAawAAAAAA/////wAAASEA////+wAAACIAUQB1AGkAYwBrAEMAbwBtAG0AYQBuAGQAcwBEAG8AYwBrAAAAAAD/////AAABfgD///8AAAOPAAABpgAAAAQAAAAEAAAACAAAAAj8AAAAAQAAAAIAAAACAAAAFgBtAGEAaQBuAFQAbwBvAGwAQgBhAHIAAAAAAP////8AAAAAAAAAAAAAABwAcwBlAHMAcwBpAG8AbgBUAG8AbwBsAGIAYQByAAAAANb/////AAAAAAAAAAA=
  '';
}
