{
  config,
  lib,
  pkgs,
  ...
}:

# Reusable KDE Plasma 6 desktop look: a single top panel, fonts, cursor, and one
# HiDPI knob (desktop.scale). Pure home-manager + plasma-manager, so any host's
# home.nix just imports this file and sets desktop.scale — the look is identical
# everywhere with no per-machine GUI setup.
#
# overrideConfig is OFF: plasma-manager asserts the settings declared here but does
# NOT wipe the rest, so live GUI changes persist across rebuilds (nix seeds the
# look; the GUI stays authoritative for anything not declared below). It was true
# — the "wipe and rewrite every generation" mode — which is why hand-tweaks kept
# reverting. Trade-off: desktop state now lives in ~/.config, so it's no longer
# fully reproducible from this flake. Flip back to true to reclaim that.
# Display scale is the one exception — Plasma keeps it per-monitor (keyed by EDID
# hash) with no static option, so it's seeded via a run-once login hook below.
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
    # false → GUI changes persist (plasma-manager only asserts what's declared
    # below, it never wipes). true was the "always fresh" reset-every-rebuild mode.
    overrideConfig = false;

    workspace.lookAndFeel = "org.kde.breezedark.desktop";
    workspace.colorScheme = "BreezeDark";

    workspace.cursor = {
      theme = "breeze_cursors";
      size = 24;
    };

    # Wallpaper — DarkestHour, a KPackage shipped by plasma-workspace-wallpapers.
    # Declared here because overrideConfig (above) rewrites the managed Plasma rc
    # files on every rebuild/login; without this, any GUI pick reverts to default.
    workspace.wallpaper =
      "${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers/DarkestHour";

    # Lock screen uses the same image.
    kscreenlocker.appearance.wallpaper =
      "${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers/DarkestHour";

    # Font roles split by purpose. UI chrome (general, small, toolbar, menu,
    # window titles) is PROPORTIONAL Noto Sans (cfg.fonts.sans) — monospace looks
    # wide and clunky in menus and titlebars. Only fixedWidth stays monospace,
    # matching the Konsole profile below. Families AND sizes come from
    # modules/fonts.nix (the single source of truth); nothing is named here.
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
        # Menu bar + toolbar labels use the SMALL size, not ui: at scale 1.75 the
        # 12pt ui font (≈21px) made the top chrome rows (menu bar, Kate/Konsole
        # toolbars) tall. These two rows are pure chrome, so 8pt (≈14px, lands on
        # whole pixels) shrinks them without touching document text or the panel.
        toolbar = sans cfg.fonts.sizes.small;
        menu = sans cfg.fonts.sizes.small;
        windowTitle = sans cfg.fonts.sizes.ui;
        fixedWidth = mono cfg.fonts.sizes.ui;
      };

    # Four virtual desktops in a single row, like XFCE's default workspaces — the
    # pager widget in the panel is empty/pointless with Plasma's default of one.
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
      # Slim window frame: no side/bottom borders and small titlebar buttons,
      # so the titlebar strip is as short as the (reduced) title font allows.
      "org.kde.kdecoration2" = {
        BorderSize = "None";
        BorderSizeAuto = false;
      };
    };

    # Breeze titlebar button size. Smaller buttons let the titlebar shrink to
    # the window-title font height instead of being padded out by big buttons.
    configFile.breezerc."Windeco".ButtonSize = "ButtonSmall";

    # Hide both Konsole toolbars (main + session). Konsole stores each toolbar's
    # visibility as a NESTED subgroup of its window group, keyed by the toolbar's
    # objectName: [MainWindow][mainToolBar] / [MainWindow][sessionToolbar] with
    # Hidden=true. plasma-manager renders the "Group][SubGroup" attr name verbatim
    # into the bracket header. overrideConfig means the GUI "Settings > Toolbars"
    # toggle won't stick across rebuilds, so it's declared here instead. Verified
    # via dbus: a konsole launched with these set reports isToolBarVisible=false.
    configFile.konsolerc."MainWindow][mainToolBar".Hidden = true;
    configFile.konsolerc."MainWindow][sessionToolbar".Hidden = true;

    # Konsole tab bar. The profile (font/size) is set via programs.konsole below;
    # these are the global tab-bar behaviours that live in konsolerc:
    #   CloseTabOnMiddleMouseButton → middle-click a tab to close it (the × is
    #     hidden, see the QSS below — so this is how you close a tab)
    #   TabBarVisibility            → always show the bar (even with one tab)
    #   ExpandTabWidth = false      → tabs stay their own width (visible gaps)
    #   TabBarUseUserStyleSheet     → apply the QSS below for visible separators
    # NOTE: CloseTabButton is omitted on purpose — it doesn't reliably hide the
    # per-tab × (Konsole shows it anyway), so the QSS does it instead. Konsole
    # also can't stack tabs on multiple rows, so that's intentionally absent.
    configFile.konsolerc.TabBar = {
      CloseTabOnMiddleMouseButton = true;
      NewTabButton = false;
      TabBarVisibility = "AlwaysShowTabBar";
      ExpandTabWidth = false;
      TabBarUseUserStyleSheet = true;
      TabBarUserStyleSheetFile = "${config.xdg.configHome}/konsole/tabbar.qss";
    };

    panels = [
      {
        location = "top";
        # Logical px (Plasma multiplies by the display scale). 32 is the normal
        # bar; drop toward 24 only if the tray/clock feel too tall.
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

  # Konsole profile: family and size from modules/fonts.nix (mono +
  # sizes.terminal). This only sets the DEFAULT; Ctrl+= / Ctrl+- still zoom live.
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

  # Stylesheet that clearly separates Konsole tabs (the default bar runs them
  # together). Referenced by TabBarUserStyleSheetFile above. A real gap between
  # tabs (margin) plus a light border makes the boundaries obvious on a dark
  # theme; the selected tab gets the full highlight colour so it stands out.
  config.xdg.configFile."konsole/tabbar.qss".text = ''
    QTabBar::tab {
      border: 1px solid palette(light);
      border-radius: 3px;
      padding: 4px 12px;
      margin: 2px 4px;
    }
    QTabBar::tab:selected {
      border: 1px solid palette(highlight);
      background: palette(highlight);
      color: palette(highlighted-text);
    }
    QTabBar::tab:!selected:hover {
      background: palette(midlight);
    }
    /* Hide the per-tab × entirely; close tabs with middle-click instead. */
    QTabBar::close-button {
      image: none;
      width: 0px;
    }
  '';
}
