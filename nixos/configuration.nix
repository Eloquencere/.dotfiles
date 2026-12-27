# Thoughts over the Nix experience
# Cons
# A distrobox session needs to be started in the first due to nix's non standard file system
# Underwhelming hyprland experience as xilinx doesn't render well & the font is broken
# Defaulting to Gnome brings me back to ubuntu, but ubuntu's gnome is configured well, meaning more time to invest in nix to make it match
# surfshark, notion  is not there, rust desk takes a long time to compile
# Pros
# Boot is fast & everything is customizable, best for gaming
# config.nix is the best way to go about stuff

{ config, pkgs, lib, appManager, ... }:
let
  wallpaper = "file://${pkgs.nixos-artwork.wallpapers.catppuccin-macchiato}/share/backgrounds/nixos/nixos-wallpaper-catppuccin-macchiato.png";
  app-grid-icon = pkgs.linkFarm "nixos-app-grid-icon" [{
    name = "share/icons/hicolor/scalable/actions/view-app-grid-user-symbolic.svg";
    path = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake-white.svg";
  }];
in
{
  imports = [ ./hardware-configuration.nix ];

  # WARN: Setup pika backup, hermes
  # Ensure that every line in my ubuntu setup finds a place here
  # setup disko

  system = {
    stateVersion = "26.11";
    autoUpgrade.enable = true;
  };
  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      trusted-users = [ "root" "@wheel" ];
      use-xdg-base-directories = true;
    };
    optimise = { automatic = true; dates = [ "weekly" ]; };
    gc = { automatic = true; dates = "weekly"; options = "--delete-older-than 14d"; };
  };
  documentation.nixos.enable = false;

  # hardware.enableAllFirmware = true;
  # services.fwupd.enable = true;
  hardware = {
      # cpu.amd.updateMicrocode = true;
      graphics = {
        enable = true;
        enable32Bit = true;
        # extraPackages = with pkgs; [ nvidia-vaapi-driver ];
      };
      # nvidia = {
      #   modesetting.enable = true;
      #   powerManagement.enable = true;
      #   # dynamicBoost.enable = true; # unsure
      #   open = true;
      #   nvidiaSettings = true;
      # };
  };
  # services.xserver.videoDrivers = [ "nvidia" ];

  hardware = {
    uinput.enable = true; # kanata
    # sane.enable = true;
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
  };
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa = {
      enable = true;
      support32Bit = true;
    };
  };

  fileSystems."/".options = [ "noatime" ];
  # services.fstrim.enable = true;

  boot = {
    supportedFilesystems = [ "exfat" "ntfs" ];
    consoleLogLevel = 3;
    kernelParams = [
      # Silent boot
      "quiet"
      "udev.log_level=3"
      "vt.global_cursor_default=0"
      "systemd.show_status=false"
      "rd.systemd.show_status=false"
      "rd.udev.log_level=3"
      # "amd_pstate=active"
    ];
    tmp.cleanOnBoot = true;
    loader = {
      timeout = 2;
      efi.canTouchEfiVariables = true;
      systemd-boot = {
        enable = true;
        configurationLimit = 5;
      };
    };
    plymouth = {
      enable = true;
      theme = "bgrt";
    };
  };
  boot.kernelModules = [ "ntsync" ];
  services.udev.extraRules = ''
    KERNEL=="ntsync", MODE="0660", GROUP="users"
    # Vivado
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="1443", MODE:="0660", GROUP:="dialout"
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="03fd", MODE:="0660", GROUP:="dialout"
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="0403", ATTR{manufacturer}=="Digilent", MODE:="0660", GROUP:="dialout"
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="0403", ATTR{manufacturer}=="Xilinx", MODE:="0660", GROUP:="dialout"
  '';

  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";
  services.resolved.enable = true;
  networking = {
    hostName = "dev-machine";
    networkmanager = {
      enable = true;
      dns = "systemd-resolved";
    };
    nameservers = [
      # Cloudflare
      "1.1.1.2" "2606:4700:4700::1112"
      "1.0.0.2" "2606:4700:4700::1002"
      # Quad9
      "9.9.9.9"         "2620:fe::fe"
      "149.112.112.112" "2620:fe::9"
    ];
    firewall.enable = true;
    modemmanager.enable = false;
  };
  services.tailscale.enable = true;
  networking.firewall = {
    trustedInterfaces = [ "tailscale0" ];
    #  GSConnect
    allowedTCPPortRanges = [ { from = 1714; to = 1764; } ];
    allowedUDPPortRanges = [ { from = 1714; to = 1764; } ];
  };

  systemd.sleep.settings.Sleep = {
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspendThenHibernate = "no";
  };

  services = {
    desktopManager.gnome.enable = true;
    displayManager.gdm.enable = true;
    gnome = {
      sushi.enable = false;
      rygel.enable = false;
      evolution-data-server.enable = lib.mkForce false; # no mail/calendar backend
      gnome-user-share.enable = false;
      gnome-online-accounts.enable = false; # no gnome online accounts UI
      gnome-browser-connector.enable = false;
      gnome-remote-desktop.enable = false;
    };
  };
  environment.gnome.excludePackages = with pkgs; [
    yelp showtime simple-scan snapshot baobab epiphany decibels seahorse
    gnome-maps gnome-music gnome-weather gnome-contacts gnome-calendar
    gnome-characters gnome-connections gnome-console gnome-system-monitor
    gnome-calculator gnome-extensions-app gnome-tour gnome-user-docs gnome-font-viewer
  ];

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [ nerd-fonts.ubuntu-sans ];
  };
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [ libxkbcommon libX11 libXi libXtst ];
  };

  users.users.eloquencer = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "libvirtd" "input" "uinput" "dialout" "video" "render" ];
    shell = pkgs.zsh;
    linger = true; # Hermes user service starts without a login session

    # WARN: VM tests
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILAZft34kIana0ISEe6V6MRkiDUCqIH2ckKveMXyF2ZH eloquencer@host-nixos-vm"
    ];
  };

  # xdg.directories.enable = true; # inserts an extra / at the end for all vars
  environment.sessionVariables = {
    XDG_CONFIG_HOME = "$HOME/.config";
    XDG_CACHE_HOME = "$HOME/.cache";
    XDG_DATA_HOME = "$HOME/.local/share";
    XDG_STATE_HOME = "$HOME/.local/state";
  };

  programs.zsh = {
    enable = true;
    enableGlobalCompInit = false;
    histFile = "/dev/null";
  };
  environment.sessionVariables.ZDOTDIR = "$XDG_CONFIG_HOME/zsh";
  programs = {
    nano.enable = false;
    neovim = {
      enable = true;
      defaultEditor = true;
    };
  };
  programs.appimage = { enable = true; binfmt = true; };
  programs.brave = {
    enable = true;
    policies = {
      TorDisabled = false;
      BraveWaybackMachineEnabled = false;
      EmailAliasesEnabled = true;
      BraveSpeedreaderEnabled = true;
      BraveP3AEnabled = false;
      BraveStatsPingEnabled = false;
    };
  };
  xdg.mime.defaultApplications = {
    "x-scheme-handler/mailto" = "brave-browser.desktop";
  };
  programs.virt-manager.enable = true;
  virtualisation = {
    spiceUSBRedirection.enable = true;
    libvirtd = {
      enable = true;
      qemu.swtpm.enable = true;
    };
    podman = {
      enable = true;
      dockerCompat = true;
    };
  };
  programs = {
    steam = {
      enable = true;
      gamescopeSession.enable = true;
      extraCompatPackages = with pkgs; [ proton-ge-bin ];
    };
    gamescope = {
      enable = true;
      capSysNice = true;
      # enableWsi = true;
    };
    gamemode.enable = true;
  };

  environment.systemPackages = with pkgs; [
    # System
    python3 pkg-config gnumake gcc gdb valgrind strace
    yaru-theme wl-clipboard xclip
    # Apps
    mission-center vlc gnome-extension-manager onlyoffice-desktopeditors
    qalculate-gtk ghostty distrobox gradia appManager drawy
    pika-backup epsonscan2
    # CLI
    git stow trash-cli dos2unix
    btop unrar unzip ffmpeg
    # Virtualisation
    vulkan-tools wineWow64Packages.waylandFull ryubing
    # Extensions
    gnomeExtensions.dash-to-dock app-grid-icon
    gnomeExtensions.desktop-icons-ng-ding
    gnomeExtensions.bluetooth-battery-meter
    gnomeExtensions.just-perfection
    gnomeExtensions.copyous
    # gnomeExtensions.space-bar
    # gnomeExtensions.blur-my-shell
    # gnomeExtensions.custom-hot-corners-extended
  ];
  xdg.terminal-exec = {
    settings.default = [ "com.mitchellh.ghostty.desktop" ];
  };
  environment.sessionVariables = {
    TERMINAL = "ghostty";
  };
  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "ghostty";
  };

  programs.dconf.profiles.user.databases = [
    {
      settings = {
        "org/gnome/settings-daemon/plugins/power" = {
          sleep-inactive-ac-type = "suspend";
          sleep-inactive-ac-timeout = lib.gvariant.mkInt32 300;
          sleep-inactive-battery-type = "suspend";
          sleep-inactive-battery-timeout = lib.gvariant.mkInt32 300;
        };
        "org/gnome/settings-daemon/plugins/media-keys" = {
          custom-keybindings = [
            "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
            "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/"
          ];
        };
        "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
          name = "Qalculate Calculator";
          command = "${pkgs.qalculate-gtk}/bin/qalculate-gtk";
          binding = "XF86Calculator";
        };
        "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1" = {
          name = "ghostty";
          command = "${pkgs.ghostty}/bin/ghostty";
          binding = "<Alt><Shift>w";
        };

        "org/gnome/desktop/sound" = {
          event-sounds = true;
        };

        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          accent-color = "blue";
          gtk-theme = "Yaru-blue-dark";
          icon-theme = "Yaru-blue-dark";
          monospace-font-name = "Ubuntu Sans Mono 11";
        };
        "org/gnome/TextEditor" = {
          style-scheme = "classic-dark";
          restore-session = false;
          show-line-numbers = true;
          highlight-current-line = true;
          tab-width = lib.gvariant.mkUint32 4;
          custom-font = "Monospace 12";
        };
        "org/gnome/nautilus/icon-view" = {
          default-zoom-level = "small-plus";
          captions = [ "size" "none" "none" ];
        };
        
        "org/gnome/shell/extensions/ding" = {
          show-home = false;
          show-trash = false;
          start-corner = "top-left";
        };

        "org/gnome/desktop/background" = {
          picture-uri = wallpaper;
          picture-uri-dark = wallpaper;
          picture-options = "zoom";
        };
        "org/gnome/desktop/screensaver" = {
          picture-uri = wallpaper;
          picture-options = "zoom";
          lock-enabled = true;
        };
        "org/gnome/settings-daemon/plugins/housekeeping" = {
          donation-reminder-enabled = false;
        };
        "org/gnome/shell" = {
          disable-user-extensions = false;
          enabled-extensions = [
            "dash-to-dock@micxgx.gmail.com"
            "ding@rastersoft.com"
            "Bluetooth-Battery-Meter@maniacx.github.com"
            "custom-hot-corners-extended@G-dH.github.com"
            "just-perfection-desktop@just-perfection"
            "blur-my-shell@aunetx"
            "space-bar@luchrioh"
            "copyous@boerdereinar.dev"
            "gradia-integration@alexandervanhee.github.io"
          ];
        };

       "org/gnome/shell/extensions/dash-to-dock" = {
         dash-max-icon-size = lib.gvariant.mkInt32 52;
         dock-position = "BOTTOM";
         click-action = "minimize-or-previews";
         autohide-in-fullscreen = true;
         dock-fixed = false;
         extend-height = false;
         show-mounts-only-mounted = true;
         multi-monitor = true;
         isolate-monitors = true;
         show-trash = true;
       };

       "org/gnome/shell/extensions/Bluetooth-Battery-Meter" = {
         popup-in-quick-settings = false;
         enable-battery-level-icon = false;
         enable-battery-level-text = true;
         indicator-type = lib.gvariant.mkInt32 0;
       };

       "org/gnome/shell/extensions/custom-hot-corners-extended/misc" = {
         panel-menu-enable = false;
         show-osd-monitor-indexes = false;
       };

       "org/gnome/shell/extensions/custom-hot-corners-extended/monitor-0-top-left-0" = {
         action = "toggle-applications";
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
         startup-status = lib.gvariant.mkInt32 1;
         search = false;
         workspace = false; # not sure
         workspaces-in-app-grid = true;
       };

       "org/gnome/shell/extensions/blur-my-shell/appfolder" = {
         style-dialogs = lib.gvariant.mkInt32 2;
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

       "org/gnome/shell/extensions/space-bar/behavior/always-show-numbers" = {
         always-show-numbers = true;
         smart-workspace-names = false;
         enable-activate-workspace-shortcuts = false;
         enable-move-to-workspace-shortcuts = true;
         open-menu = lib.gvariant.mkEmptyArray lib.gvariant.type.string;
       };

       "org/gnome/shell/extensions/advanced-alt-tab-window-switcher" = {
         switcher-popup-monitor = lib.gvariant.mkInt32 3;
       };

       "org/gnome/shell/extensions/copyous" = {
         show-indicator = false;
         auto-hide-search = true;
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
           "org.gnome.Documents.desktop" # NOTE: idk what this is
         ];
       };

       # "org/gnome/shell/extensions/display-brightness-ddcutil" = {
       #   button-location = 1;
       # };
      };
    }
  ];

  # WARN: VM stuff
  services = {
    qemuGuest.enable = true;
    spice-vdagentd.enable = true;
    openssh = {
      enable = true;
      settings = { PasswordAuthentication = false; KbdInteractiveAuthentication = false; PermitRootLogin = "no"; };
    };
  };


  # # Disappointing Hyprland stuff
  # # Hyprland pkgs
  # waybar rofi kitty swww wofi quickshell
  # libnotify dunst 
  # wl-clipboard
  # programs.hyprland = {
  #       enable = true;
  #       xwayland.enable = true;
  #     # nvidiaPatches = true;
  # };
  # services.displayManager = {
  #   defaultSession = "hyprland";
  #   sddm = {
  #       enable = true;
  #       wayland.enable = true;
  #   };
  # };
  # xdg.portal = {
  #     enable = true;
  #       extraPortals = [
  #             pkgs.xdg-desktop-portal-hyprland
  #             pkgs.xdg-desktop-portal-gtk
  #       ];
  # };
  # environment.sessionVariables = {
  #     # Hint electron apps to use wayland
  #     NIXOS_OZONE_WL = "1";
  #     # if cursor becomes invisible
  #     # WLR_NO_HARDWARE_CURSORS = "1";
  #       # LIBVA_DRIVER_NAME = "nvidia";
  #       # __GLX_VENDOR_LIBRARY_NAME = "nvidia";
  # };
}
