# Thoughts over the Nix experience
# Cons
# A distrobox session needs to be started in the first due to nix's non standard file system
# Underwhelming hyprland experience as xilinx doesn't render well & the font is broken
# Defaulting to Gnome brings me back to ubuntu, but ubuntu's gnome is configured well, meaning more time to invest in nix to make it match
# Distrobox setup inherits tools from nix so stuff like rustup might break without warning
# Pros
# Boot is fast & everything is customizable, best for gaming
# config.nix is the best way to go about stuff

{ inputs, config, pkgs, lib, ... }:
let
  wallpaper = "file://${pkgs.nixos-artwork.wallpapers.catppuccin-macchiato}/share/backgrounds/nixos/nixos-wallpaper-catppuccin-macchiato.png";
  app-grid-icon = pkgs.linkFarm "nixos-app-grid-icon" [{
    name = "share/icons/hicolor/scalable/actions/view-app-grid-user-symbolic.svg";
    path = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake-white.svg";
  }];
in
{
  imports = [ ./hardware-configuration.nix ];

  system = {
    stateVersion = "26.11";
    autoUpgrade = {
      enable = true;
      dates = "weekly";
      flake = inputs.self.outPath;
      flags = [ "--update-input" "nixpkgs" "-L" ];
    };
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
  # hardware.sane.enable = true;

  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa = {
      enable = true;
      support32Bit = true;
    };
  };
  hardware.uinput.enable = true;

  # hardware.cpu.amd.updateMicrocode = true;
  # services = {
  #   auto-cpufreq.enable = true;
  #   # fstrim.enable = true;
  # };

  hardware = {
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

  boot = {
    supportedFilesystems = [ "exfat" "ntfs" ];
    kernel.sysctl."vm.swappiness" = 10;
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
    consoleLogLevel = 3;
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
  '';

  fileSystems."/" = {
    options = [ "noatime" ];
  };

  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  services.resolved.enable = true;
  networking = {
    hostName = "dev-machine";
    networkmanager = {
      enable = true;
      dns = "systemd-resolved";
    };
    nameservers = [ "1.1.1.2" "1.0.0.2" "9.9.9.9" "2606:4700:4700::1112" "2606:4700:4700::1002" "2620:fe::fe" ];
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

  services = {
    desktopManager.gnome.enable = true;
    displayManager.gdm.enable = true;
    gnome = {
      gnome-user-share.enable = false;
      gnome-online-accounts.enable = false; # no gnome online accounts UI
      evolution-data-server.enable = lib.mkForce false; # no mail/calendar backend
      localsearch.enable = false; # no file indexer
      tinysparql.enable = false;
      gnome-browser-connector.enable = false;
      gnome-remote-desktop.enable = false;
      sushi.enable = false;
      rygel.enable = false;
    };
  };
  programs = { nano.enable = false; };
  environment.gnome.excludePackages = with pkgs; [
    yelp showtime simple-scan snapshot baobab epiphany decibels
    gnome-maps gnome-music gnome-weather gnome-contacts gnome-calendar
    gnome-characters gnome-logs gnome-connections gnome-console gnome-system-monitor
    gnome-calculator seahorse gnome-extensions-app gnome-tour gnome-user-docs gnome-font-viewer
  ];

  systemd.sleep.settings.Sleep = {
    AllowSuspend = "no";
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspendThenHibernate = "no";
  };

  users.users.eloquencer = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "libvirtd" "input" "uinput" "dialout" "video" "render" ];
    shell = pkgs.zsh;
    initialHashedPassword = "$6$QZcaDnXHiF8dwh/.$T1yrJTQogSiGmdelvTelEiY0IYkxjGTJHyyzvkoLptnKJdvhxVcTOOZh8olY1ID/v1zUzOmvCod.GgTeAcj5X1";

    # WARN: VM tests
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILAZft34kIana0ISEe6V6MRkiDUCqIH2ckKveMXyF2ZH eloquencer@host-nixos-vm"
    ];
  };

  fonts = {
    packages = with pkgs; [ ubuntu-sans-mono nerd-fonts.ubuntu-sans ];
  };
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [ libxkbcommon libX11 libXi libXtst ];
  };

  programs.zsh = {
    enable = true;
    enableGlobalCompInit = false;
    histFile = "/dev/null";
  };
  environment.sessionVariables.ZDOTDIR = "$XDG_CONFIG_HOME/zsh";
  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };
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
  programs.appimage = { enable = true; binfmt = true; };
  programs = {
    steam = {
      enable = true;
      gamescopeSession.enable = true;
      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];
    };
    gamescope = {
      enable = true;
      capSysNice = true;
      # enableWsi = true;
    };
    gamemode.enable = true;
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
  environment.systemPackages = with pkgs; [
    python3
    pkg-config gnumake gcc gdb valgrind strace
    yaru-theme wl-clipboard
    mission-center vlc
    gnomeExtensions.dash-to-dock app-grid-icon
    gnomeExtensions.desktop-icons-ng-ding gnomeExtensions.bluetooth-battery-meter
    gnomeExtensions.custom-hot-corners-extended gnomeExtensions.just-perfection
    gnomeExtensions.blur-my-shell gnomeExtensions.space-bar gnomeExtensions.copyous
    gnome-extension-manager unrar unzip ffmpeg
    git btop testdisk dos2unix trash-cli stow
    qalculate-gtk ghostty distrobox
    wineWow64Packages.waylandFull
  ];
  xdg.terminal-exec = {
    settings.default = [ "com.mitchellh.ghostty.desktop" ];
  };
  environment.sessionVariables = {
    # Custom replacement for xdg.directories.enable; values intentionally have no trailing slash.
    XDG_CONFIG_HOME = "$HOME/.config";
    XDG_CACHE_HOME = "$HOME/.cache";
    XDG_DATA_HOME = "$HOME/.local/share";
    XDG_STATE_HOME = "$HOME/.local/state";
    TERMINAL = "ghostty";
    WINEPREFIX = "$XDG_DATA_HOME/wineprefixes/default";
  };

  programs.dconf.profiles.user.databases = [
    {
      settings = {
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

  # Setup pika backup, hermes & save to dotfiles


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
