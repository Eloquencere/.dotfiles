{ config, pkgs, lib, ... }:
let
  gv = lib.hm.gvariant;

  mkEntry = id: pos:
  gv.mkDictionaryEntry [
    id
    (gv.mkVariant [
      (gv.mkDictionaryEntry [ "position" (gv.mkVariant (gv.mkUint32 pos)) ])
    ])
  ];

  # Turn a list of IDs into one "page" (positions 0..n-1)
  mkPage = ids:
  builtins.genList(i: mkEntry (builtins.elemAt ids i) i)(builtins.length ids);

  mkFolder = name: apps: { inherit name apps; translate = false; };
in
{
  dconf = {
    enable = true;
    settings = {
      "org/gnome/settings-daemon/plugins/color" = {
        night-light-enabled = true;
        night-light-temperature = gv.mkUint32 3389;
        night-light-schedule-automatic = false;
        night-light-schedule-from = 0.0; # Always enabled
        night-light-schedule-to = 0.0;
      };

      "org/gnome/desktop/interface" = {
        accent-color            = "blue";
        color-scheme            = "prefer-dark";
        icon-theme              = "Yaru-blue-dark";
        gtk-theme               = "Yaru-blue-dark";

        text-scaling-factor     = 1.25;
        cursor-size             = 36;

        show-battery-percentage = true;
        clock-show-weekday      = true;
        clock-format            = "24h"; # Default
      };
      "org/gnome/desktop/datetime" = {
        automatic-timezone = true;
      };
      "org/gnome/desktop/sound" = {
        event-sounds = true;
      };

      # "org/gnome/desktop/break-reminders" = {
      #   selected-breaks = ["eyesight"];
      # };
      # "org/gnome/desktop/break-reminders/eyesight" = {
      #   # --- Time between breaks: 20 minutes (for now) ---
      #   interval-seconds = gv.mkUint32 1200;
      #   # Short eyesight break: glance away ~20s (20-20-20)
      #   duration-seconds = gv.mkUint32 20;
      #   # Snooze delay when you postpone a break
      #   delay-seconds    = gv.mkUint32 (5*60);
      #
      #   # --- Screen behaviour during a break ---
      #   fade-screen = true;    # dim the screen for the break
      #   lock-screen = false;   # do NOT lock the session
      #   play-sound  = true;    # chime when the break finishes
      #
      #   # --- Notifications ---
      #   notify          = true;  # notify when a break is due
      #   notify-upcoming = false; # skip "upcoming" spam at a 5-min cadence
      #   notify-overdue  = true;  # nag if a break is skipped/overdue
      #   countdown       = false; # avoid a big full-screen overlay every 5 min
      # };

      "org/gnome/nautilus/icon-view" = {
        default-zoom-level = "small-plus";
        captions = [ "size" "none" "none" ];
      };
      "org/gnome/nautilus/preferences" = {
        click-policy = "single";
      };

      "org/gnome/TextEditor" = {
        style-scheme = "classic-dark";
        restore-session = false;
        show-line-numbers = true;
        highlight-current-line = true;
        tab-width = gv.mkUint32 4;
        custom-font = "Monospace 12";
      };

      "org/gnome/shell/extensions/ding" = {
        show-home = false;
        start-corner = "top-left";
      };

      "org/gnome/shell/extensions/dash-to-dock" = {
        dash-max-icon-size = 52;
        dock-position = "BOTTOM";
        click-action = "minimize-or-previews";
        autohide-in-fullscreen = true;
        dock-fixed = false;
        extend-height = false;
        show-mounts-only-mounted = true;
        multi-monitor = true;
        isolate-monitors = true;
      };

      "org/gnome/shell/extensions/copyous" = {
        show-indicator = false;
        auto-hide-search = true;
      };

      "org/gnome/shell/extensions/just-perfection" = {
        activities-button = true; # set to false, when using space-bar
        keyboard-layout = false;
        accessibility-menu = false;
        quick-settings-dark-mode = false;
        quick-settings-airplane-mode = false;
        workspace-popup = false;
        switcher-popup-delay = false;
        events-button = false;
        startup-status = 1;
        search = false;
        workspace = false; # not sure
        workspaces-in-app-grid = true;
      };

      "org/gnome/shell/extensions/quick-settings-tweaks" = {
        dnd-quick-toggle-enabled = false;
        # toggles-layout-order = "[{'hide': <<false>>, 'isSystem': <<true>>, 'constructorName': <<'NMWiredToggle'>>}, {'hide': <<false>>, 'isSystem': <<true>>, 'constructorName': <<'NMWirelessToggle'>>}, {'hide': <<false>>, 'isSystem': <<true>>, 'constructorName': <<'NMModemToggle'>>}, {'hide': <<false>>, 'isSystem': <<true>>, 'constructorName': <<'NMBluetoothToggle'>>}, {'hide': <<false>>, 'isSystem': <<true>>, 'constructorName': <<'NMVpnToggle'>>}, {'hide': <<false>>, 'isSystem': <<true>>, 'constructorName': <<'BluetoothToggle'>>}, {'nonOrdered': <<true>>, 'hide': <<false>>}, {'hide': <<false>>, 'isSystem': <<true>>, 'constructorName': <<'PowerProfilesToggle'>>}, {'hide': <<false>>, 'isSystem': <<true>>, 'constructorName': <<'NightLightToggle'>>}, {'hide': <<false>>, 'isSystem': <<true>>, 'constructorName': <<'DarkModeToggle'>>}, {'hide': <<false>>, 'isSystem': <<true>>, 'constructorName': <<'KeyboardBrightnessToggle'>>}, {'hide': <<false>>, 'isSystem': <<true>>, 'constructorName': <<'RfkillToggle'>>}, {'hide': <<false>>, 'isSystem': <<true>>, 'constructorName': <<'RotationToggle'>>}, {'hide': <<false>>, 'isSystem': <<true>>, 'constructorName': <<'DndQuickToggle'>>}, {'hide': <<false>>, 'isSystem': <<true>>, 'constructorName': <<'UnsafeQuickToggle'>>}]";
      };

      "org/gnome/shell/extensions/advanced-alt-tab-window-switcher" = {
        switcher-popup-monitor = 3;
      };

      "org/gnome/shell/extensions/Bluetooth-Battery-Meter" = {
        popup-in-quick-settings = false;
        enable-battery-level-icon = false;
        enable-battery-level-text = true;
        indicator-type = 0;
      };

      "org/gnome/shell/extensions/blur-my-shell/appfolder" = {
        style-dialogs = 2;
      };
      "org/gnome/shell/extensions/blur-my-shell/dash-to-dock" = {
        blur = false;
      };
      "org/gnome/shell/extensions/blur-my-shell/panel" = {
        blur = false;
      };
      "org/gnome/shell/extensions/blur-my-shell/screenshot" = {
        blur = false;
      };

      "org/gnome/shell/extensions/custom-hot-corners-extended/misc" = {
        panel-menu-enable = false;
        show-osd-monitor-indexes = false;
      };
      "org/gnome/shell/extensions/custom-hot-corners-extended/monitor-0-top-left-0" = {
        action = "toggle-applications";
      };

      "org/gnome/settings-daemon/plugins/media-keys" = {
        calculator = [ ];
        calculator-static = [ ];
        custom-keybindings = [
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/"
        ];
      };
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
        name = "Qalculate Calculator";
        command = "flatpak run io.github.Qalculate";
        binding = "XF86Calculator";
      };
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1" = {
        name = "ghostty";
        command = "ghostty";
        binding = "<Alt><Shift>w";
      };

      "org/gnome/desktop/search-providers" = {
        sort-order = [
          "brave-browser.desktop"
          "org.gnome.Nautilus.desktop"
          "org.gnome.Settings.desktop"
          "io.github.Qalculate.desktop"
        ];
        disabled = [
          "org.gnome.clocks.desktop"
          "org.gnome.Characters.desktop"
          "org.gnome.Calendar.desktop"
          "snap-store_snap-store.desktop"
        ];
      };
      "org/gnome/desktop/app-folders" = {
        folder-children = [
          "office"
          "project-management"
          "coding"
          "kicad"
          "xilinx"
          "virtualisation"
          "games"
          "security"
          "software-management"
          "system-tools"
          "disk-utilities"
          "network-utilities"
          "language-support"
        ];
      };

      "org/gnome/desktop/app-folders/folders/office" = mkFolder "Office" [
        "onlyoffice-desktopeditors.desktop"
        "zotero.desktop"
        "drawio_drawio.desktop"
        "org.kde.drawy.desktop"
        "net.epson.epsonscan2.desktop"
        "io.github.Qalculate.desktop"
        "be.alexandervanhee.gradia.desktop"
        "org.gnome.Papers.desktop"
        "org.gnome.Loupe.desktop"
        "anomaly.hex.desktop"
      ];
      "org/gnome/desktop/app-folders/folders/project-management" = mkFolder "Project Management" [
        "org.jitsi.jitsi-meet.desktop"
        "com.rustdesk.RustDesk.desktop"
        "ai.elementlabs.lmstudio.desktop"
        "com.nousresearch.hermes.desktop"
        "signal-desktop.desktop"
      ];
      "org/gnome/desktop/app-folders/folders/coding" = mkFolder "Coding" [
        "com.microsoft.VSCode.desktop"
        "logisim-evolution-snapcraft_logisim-evolution-snapcraft.desktop"
        "org.kicad.kicad.desktop"
        "org.ghidra_sre.Ghidra.desktop"
      ];
      "org/gnome/desktop/app-folders/folders/kicad" = mkFolder "KiCAD" [
        "org.kicad.gerbview.desktop"
        "org.kicad.bitmap2component.desktop"
        "org.kicad.pcbcalculator.desktop"
        "org.kicad.pcbnew.desktop"
        "org.kicad.eeschema.desktop"
      ];
      "org/gnome/desktop/app-folders/folders/xilinx" = mkFolder "Xilinx" [
        "Add Design Tools or Devices 2025.1_1789762569527.desktop"
        "Documentation Navigator_1789762569546.desktop"
        "Manage Licenses 2025.1_1789762569527.desktop"
        "PDM 2025.1_1789762569536.desktop"
        "Uninstall 2025.1_1789762569527.desktop"
        "Uninstall DocNav_1789762569546.desktop"
        "Uninstall PDM 2025.1_1789762569537.desktop"
        "Uninstall Xilinx Information Center_1788905124993.desktop"
        "Uninstall Xilinx Information Center_1789762569516.desktop"
        "Uninstall Xilinx Information Center_1789762569517.desktop"
        "Vitis 2025.1_1789762569515.desktop"
        "Vitis Commandline Tool 2025.1_1789762569516.desktop"
        "Vitis Model Composer 2025.1_1789762569486.desktop"
        "Vivado 2025.1 Tcl Shell_1789762569526.desktop"
        "Vivado 2025.1_1789762569526.desktop"
        "Xilinx Information Center_1788905124993.desktop"
        "Xilinx Information Center_1789762569517.desktop"
        "Xilinx Information Center_1789762569518.desktop"
        "XSCT 2025.1_1789762569515.desktop"
      ];
      "org/gnome/desktop/app-folders/folders/virtualisation" = mkFolder "Virtualisation" [
        "virt-manager.desktop"
        "winboat.desktop"
        "docker-desktop.desktop"
      ];
      "org/gnome/desktop/app-folders/folders/games" = mkFolder "Games" [
        "steam.desktop"
        "com.heroicgameslauncher.hgl.desktop"
        "app.ryujinx.Ryujinx.desktop"
        "com.discordapp.Discord.desktop"
        "org.gnome.Crosswords.desktop"
        "org.gnome.Chess.desktop"
        "org.gnome.Mahjongg.desktop"
        "app.drey.MultiplicationPuzzle.desktop"
        "org.gnome.Sudoku.desktop"
        "org.gnome.Mines.desktop"
      ];
      "org/gnome/desktop/app-folders/folders/security" = mkFolder "Security" [
        "desktop-security-center_desktop-security-center.desktop"
        "gufw.desktop"
      ];
      "org/gnome/desktop/app-folders/folders/software-management" = mkFolder "Software Management" [
        "snap-store_snap-store.desktop"
        "com.github.AppManager.desktop"
        "com.mattjakeman.ExtensionManager.desktop"
        "update-manager.desktop"
      ];
      "org/gnome/desktop/app-folders/folders/system-tools" = mkFolder "System Tools" [
        "firmware-updater_firmware-updater.desktop"
        "nvidia-settings.desktop"
        "org.gnome.Sysprof.desktop"
        "org.gnome.Logs.desktop"
        "org.gnome.Yelp.desktop"
      ];
      "org/gnome/desktop/app-folders/folders/disk-utilities" = mkFolder "Disk Utilities" [
        "timeshift-gtk.desktop"
        "org.gnome.World.PikaBackup.desktop"
        "org.gnome.baobab.desktop" # Disk Usage Analyser
        "org.gnome.DiskUtility.desktop"
        "usb-creator-gtk.desktop"  # Starup Disk Creator
        "org.bleachbit.BleachBit.desktop"
        "bleachbit-root.desktop"
      ];
      "org/gnome/desktop/app-folders/folders/network-utilities" = mkFolder "Network Utilities" [
        "org.remmina.Remmina.desktop"
        "nm-connection-editor.desktop" # Advanced network configuration
        "io.github.totoshko88.RustConn.desktop"
        "xfreerdp.desktop"
      ];
      "org/gnome/desktop/app-folders/folders/language-support" = mkFolder "Language Support" [
        "org.gnome.font-viewer.desktop"
        "org.gnome.Characters.desktop"
        "gnome-language-selector.desktop"
      ];

      "org/gnome/shell" = {
        favorite-apps = [
          "org.gnome.TextEditor.desktop"
          "notion-desktop_notion-desktop.desktop"
          "md.obsidian.Obsidian.desktop"
          "brave-browser.desktop"
          "com.mitchellh.ghostty.desktop"
          "org.gnome.Nautilus.desktop"
        ];

        app-picker-layout = [
          (mkPage[
            "office"
            "project-management"
            "coding"
            "virtualisation"
            "games"
            "net.ankiweb.Anki.desktop"
            "surfshark_surfshark.desktop"
            "xdm-app.desktop"
            "net.nokyan.Resources.desktop"
          ])
          (mkPage[
            "security"
            "system-tools"
            "disk-utilities"
            "network-utilities"
            "software-management"
            "kicad"
            "xilinx"
            "language-support"
            # "io.github.diegopvlk.Cine.desktop"
            "org.gnome.Calendar.desktop"
            "org.gnome.Settings.desktop"
            "org.gnome.clocks.desktop"
          ])
        ];
      };
    };
  };
}
