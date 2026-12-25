{ config, pkgs, unstable, hermes-agent, ... }:
{
  home.stateVersion = "26.11";
  news.display = "silent";

  systemd.user.sessionVariables = {
    FZF_DEFAULT_OPTS = "--ansi";
    STARSHIP_CONFIG = "${config.xdg.configHome}/starship/starship.toml";
    ATUIN_HOME = "${config.xdg.dataHome}/atuin";
    ATUIN_CONFIG_DIR = "${config.xdg.configHome}/atuin";
  };

  # Ensure that everything in my ubuntu install scripts is in here

  imports = [
    hermes-agent.homeManagerModules.default
    ./dconf.nix
  ];

  services.hermes-agent = {
    enable = true;
    hermesHome = "${config.xdg.dataHome}/hermes";
  };
  
  home.packages = with pkgs; [
    starship atuin zoxide
    eza fd bat ripgrep duf delta tree-sitter
    fzf croc
    rclone
    gh lazygit
    tlrc cheat
    doxygen natural-docs
    hledger
    tio mise
    
    # # optional
    # lazydocker
    # jq jqp yq
    # scriptisto hyperfine
    # presenterm
    # carapace # needs to mature a lot
    # pandoc mprocs
  ];

  systemd.user.services.kanata = {
    Unit = {
      Description = "Kanata keyboard remapper";
      PartOf = [ "graphical-session.target" ];
      ConditionPathExists = "%E/kanata/config.kbd";
    };
    Service = {
      ExecStart = "${pkgs.kanata}/bin/kanata --cfg %E/kanata/config.kbd";
      Restart = "on-failure";
      RestartSec = 3;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  systemd.user.services.opencode = {
    Unit = {
      Description = "opencode background server";
      StartLimitIntervalSec = 0;
      ConditionPathExists = "%h/.local/share/mise/shims/opencode";
    };
    Service = {
      Type = "simple";
      ExecStart = "%h/.local/share/mise/shims/opencode serve --service";
      Restart = "on-failure";
      RestartSec = "5s";
    };
    Install.WantedBy = [ "default.target" ];
  };

  # WARN: Virtual machine
  systemd.user.services.spice-vdagent = {
    Unit = {
      Description = "SPICE guest agent (clipboard sharing)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.spice-vdagent}/bin/spice-vdagent -x";
      Restart = "always";
      RestartSec = 2;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # dconf.settings = {
  #   "org/gnome/desktop/interface" = {
  #     color-scheme = "prefer-dark";
  #     accent-color = "blue";
  #     gtk-theme = "Yaru-blue-dark";
  #     icon-theme = "Yaru-blue-dark-nixos"; # Yaru-blue-dark + NixOS snowflake as app-grid button
  #     cursor-theme = "Adwaita";
  #     cursor-size = 36;
  #     font-name = "Adwaita Sans 11";
  #     document-font-name = "Adwaita Sans 12";
  #     monospace-font-name = "Ubuntu Sans Mono 11";
  #     clock-format = "24h";
  #     clock-show-weekday = true;
  #     clock-show-date = true;
  #     clock-show-seconds = false;
  #     enable-hot-corners = false;
  #   };
  #
  #   "org/gnome/desktop/background" = {
  #     picture-uri = "file://${wallpaper}";
  #     picture-uri-dark = "file://${wallpaper}";
  #     picture-options = "zoom";
  #   };
  #
  #   "org/gnome/desktop/screensaver" = {
  #     picture-uri = "file://${wallpaper}";
  #     picture-options = "zoom";
  #     lock-enabled = true;
  #   };
  #
  #   # GNOME 49+ donation reminder (gnome-settings-daemon housekeeping plugin).
  #   "org/gnome/settings-daemon/plugins/housekeeping" = {
  #     donation-reminder-enabled = false;
  #   };
  #
  #   # Privacy: never send usage stats or technical (crash) reports.
  #   "org/gnome/desktop/privacy" = {
  #     report-technical-problems = false;
  #     send-software-usage-stats = false;
  #   };
  #
  #   "org/gnome/desktop/wm/preferences" = {
  #     button-layout = "appmenu:minimize,maximize,close";
  #     titlebar-font = "Adwaita Sans Bold 11";
  #     titlebar-uses-system-font = true;
  #   };
  #
  #   # VM: no battery/lid — never blank or suspend the session.
  #   "org/gnome/desktop/session" = {
  #     idle-delay = gv.mkUint32 0;
  #   };
  #   "org/gnome/settings-daemon/plugins/power" = {
  #     sleep-inactive-ac-type = "nothing";
  #   };
  #
  #   "org/gnome/shell" = {
  #     disable-user-extensions = false;
  #     enabled-extensions = [ "dash-to-dock@micxgx.gmail.com" ];
  #     favorite-apps = [
  #       "org.gnome.Nautilus.desktop"
  #       "org.gnome.Console.desktop"
  #       "org.gnome.TextEditor.desktop"
  #       "org.gnome.Settings.desktop"
  #     ];
  #   };
  #
  #   # One extension, set up like the host's Ubuntu dock.
  #   "org/gnome/shell/extensions/dash-to-dock" = {
  #     dock-position = "BOTTOM";
  #     dock-fixed = false;
  #     autohide = true;
  #     intellihide = true;
  #     intellihide-mode = "FOCUS_APPLICATION_WINDOWS";
  #     extend-height = false;
  #     always-center-icons = false;
  #     dash-max-icon-size = 52;
  #     background-opacity = gv.mkDouble 0.8;
  #     height-fraction = gv.mkDouble 0.9;
  #     animation-time = gv.mkDouble 0.2;
  #     show-delay = gv.mkDouble 0.25;
  #     hide-delay = gv.mkDouble 0.2;
  #     click-action = "minimize-or-previews";
  #     scroll-action = "do-nothing";
  #     scroll-switch-workspace = true;
  #     show-apps-always-in-the-edge = true;
  #     show-favorites = true;
  #     show-running = true;
  #     show-trash = false;
  #     show-mounts = false;
  #     isolate-monitors = true;
  #     isolate-locations = true;
  #   };
  # };
  #
  # # GTK apps (non-libadwaita) follow the same Yaru-blue-dark theme.
  # gtk = {
  #   enable = true;
  #   gtk2.enable = false;
  #   colorScheme = "dark";
  #   theme.name = "Yaru-blue-dark";
  #   iconTheme.name = "Yaru-blue-dark-nixos";
  #   cursorTheme = {
  #     name = "Adwaita";
  #     size = 36;
  #   };
  #   font = {
  #     name = "Adwaita Sans";
  #     size = 11;
  #   };
  # };

  # virtio-gpu defaults to 1280x800; pin the SPICE display to 1080p60 like the
  # host screen (mutter reads this at session start).
  xdg.configFile."monitors.xml".text = ''
    <monitors version="2">
      <configuration>
        <layoutmode>logical</layoutmode>
        <logicalmonitor>
          <x>0</x>
          <y>0</y>
          <scale>1</scale>
          <primary>yes</primary>
          <monitor>
            <monitorspec>
              <connector>Virtual-1</connector>
              <vendor>RHT</vendor>
              <product>QEMU Monitor</product>
              <serial>0x00000000</serial>
            </monitorspec>
            <mode>
              <width>1920</width>
              <height>1080</height>
              <rate>60.000</rate>
            </mode>
          </monitor>
        </logicalmonitor>
      </configuration>
    </monitors>
  '';
}
