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

  mkPage = ids:
  builtins.genList(i: mkEntry (builtins.elemAt ids i) i)(builtins.length ids);
in
{
  dconf = {
    enable = true;
    settings = {
      # "org/gnome/settings-daemon/plugins/color" = {
      #   night-light-enabled = true;
      #   night-light-temperature = lib.gvariant.mkUint32 3389;
      #   night-light-schedule-automatic = false;
      #   night-light-schedule-from = 0.0; # Always enabled
      #   night-light-schedule-to = 0.0;
      # };

      # "org/gnome/desktop/interface" = {
      #   text-scaling-factor     = 1.25;
      #   cursor-size = gv.mkInt32 36;
      #
      #   show-battery-percentage = true;
      # };

      # "org/gnome/nautilus/preferences" = {
      #   click-policy = "single";
      # };

      # "org/gnome/desktop/break-reminders" = {
      #   selected-breaks = ["eyesight"];
      # };
      #
      # "org/gnome/desktop/break-reminders/eyesight" = {
      #   # --- Time between breaks: 20 minutes (for now) ---
      #   interval-seconds = lib.gvariant.mkUint32 1200;
      #   # Short eyesight break: glance away ~20s (20-20-20)
      #   duration-seconds = lib.gvariant.mkUint32 20;
      #   # Snooze delay when you postpone a break
      #   delay-seconds    = lib.gvariant.mkUint32 (5*60);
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

      "org/gnome/desktop/app-folders" = {
        folder-children = [ 
          "office"
          "project-management"
          "coding"
          "kicad"
          "virtualisation"
          "games"
          "security"
          "software-management"
          "system-tools"
          "disk-utilities"
          "network-utilities"
          "language-support"
          "scrcpy"
        ];
      };

      "org/gnome/desktop/app-folders/folders/office" = {
        name = "Office";
        translate = false;
        apps = [
          "onlyoffice-desktopeditors.desktop"
          "zotero.desktop"
          "drawio_drawio.desktop"
          "org.kde.drawy.desktop"
          "com.github.jeromerobert.pdfarranger.desktop"
          "net.epson.epsonscan2.desktop"
          "io.github.Qalculate.desktop"
          "be.alexandervanhee.gradia.desktop"
          "org.gnome.Papers.desktop"
          "org.gnome.Loupe.desktop"
          "anomaly.hex.desktop"
        ];
      };
      "org/gnome/desktop/app-folders/folders/project-management" = {
        name = "Project Management";
        translate = false;
        apps = [
          "org.jitsi.jitsi-meet.desktop"
          "com.rustdesk.RustDesk.desktop"
          "ai.elementlabs.lmstudio.desktop"
          "com.nousresearch.hermes.desktop"
          "signal-desktop.desktop"
        ];
      };
      "org/gnome/desktop/app-folders/folders/coding" = {
        name = "Coding";
        translate = false;
        apps = [
          "com.microsoft.VSCode.desktop"
          "antigravity.desktop"
          "logisim-evolution-snapcraft_logisim-evolution-snapcraft.desktop"
          "org.kicad.kicad.desktop"
          "org.ghidra_sre.Ghidra.desktop"
        ];
      };
      "org/gnome/desktop/app-folders/folders/kicad" = {
        name = "KiCAD";
        translate = false;
        apps = [
          "org.kicad.gerbview.desktop"
          "org.kicad.bitmap2component.desktop"
          "org.kicad.pcbcalculator.desktop"
          "org.kicad.pcbnew.desktop"
          "org.kicad.eeschema.desktop"
        ];
      };
      "org/gnome/desktop/app-folders/folders/virtualisation" = {
        name = "Virtualisation";
        translate = false;
        apps = [
          "virt-manager.desktop"
          "winboat.desktop"
          "docker-desktop.desktop"
        ];
      };
      "org/gnome/desktop/app-folders/folders/games" = {
        name = "Games";
        translate = false;
        apps = [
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
      };
      "org/gnome/desktop/app-folders/folders/security" = {
        name = "Security";
        translate = false;
        apps = [
          "desktop-security-center_desktop-security-center.desktop"
          "gufw.desktop"
        ];
      };
      "org/gnome/desktop/app-folders/folders/software-management" = {
        name = "Software Management";
        translate = false;
        apps = [
          "snap-store_snap-store.desktop"
          "org.gnome.Software.desktop"
          "com.github.AppManager.desktop"
          "com.mattjakeman.ExtensionManager.desktop"
          "software-properties-gtk.desktop" # Software & Updates
          "update-manager.desktop"
        ];
      };
      "org/gnome/desktop/app-folders/folders/system-tools" = {
        name = "System Tools";
        translate = false;
        apps = [
          "firmware-updater_firmware-updater.desktop"
          "nvidia-settings.desktop"
          "org.gnome.Sysprof.desktop"
          "org.gnome.Logs.desktop"
          "org.gnome.Yelp.desktop"
        ];
      };
      "org/gnome/desktop/app-folders/folders/disk-utilities" = {
        name = "Disk Utilities";
        translate = false;
        apps = [
          "timeshift-gtk.desktop"
          "org.gnome.World.PikaBackup.desktop"
          "org.gnome.baobab.desktop" # Disk Usage Analyser
          "org.gnome.DiskUtility.desktop"
          "usb-creator-gtk.desktop"  # Starup Disk Creator
          "org.bleachbit.BleachBit.desktop"
          "bleachbit-root.desktop"
          "org.gnome.FileRoller.desktop"
        ];
      };
      "org/gnome/desktop/app-folders/folders/network-utilities" = {
        name = "Network Utilities";
        translate = false;
        apps = [
          "org.remmina.Remmina.desktop"
          "nm-connection-editor.desktop" # Advanced network configuration
          "io.github.totoshko88.RustConn.desktop"
          "xfreerdp.desktop"
        ];
      };
      "org/gnome/desktop/app-folders/folders/language-support" = {
        name = "Language Support";
        translate = false;
        apps = [
          "org.gnome.font-viewer.desktop"
          "org.gnome.Characters.desktop"
          "gnome-language-selector.desktop"
        ];
      };
      "org/gnome/desktop/app-folders/folders/scrcpy" = {
        name = "Scrcpy";
        translate = false;
        apps = [
          "scrcpy.desktop"
          "scrcpy-console.desktop"
        ];
      };

      "org/gnome/shell" = {
        favorite-apps = [
          "org.gnome.TextEditor.desktop"
          "notion-desktop_notion-desktop.desktop"
          "md.obsidian.Obsidian.desktop"
          "brave-browser.desktop"
          "com.mitchellh.ghostty.desktop"
          "org.gnome.Nautilus.desktop"
        ];

        app-picker-layout = with lib; [
          (mkPage[
            "office"
            "project-management"
            "coding"
            "virtualisation"
            "games"
            "net.ankiweb.Anki.desktop"
            "surfshark_surfshark.desktop"
            "xdm-app.desktop"
            "tv.kodi.Kodi.desktop"
            "net.nokyan.Resources.desktop"
          ])
          (mkPage[
            "security"
            "system-tools"
            "disk-utilities"
            "network-utilities"
            "software-management"
            "kicad"
            "language-support"
            "scrcpy"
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

