{ config, pkgs, unstable, lib, username, ... }:
{
  imports = [
    ./dconf.nix
  ];

  programs.home-manager.enable = true;
  home = {
    stateVersion = "26.05";
    username = username;
    homeDirectory = "/home/${username}";
  };
  news.display = "silent";

  nix.assumeXdg = true;
  nix.gc = {
    persistent = true;
    automatic = true;
    dates = "weekly";
  };
  home.activation.homeManagerPrune = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.nix}/bin/nix-env --profile "${config.xdg.stateHome}/nix/profiles/home-manager" --delete-generations +5
  '';

  # Nerd Fonts for terminal icons (Starship, etc.)
  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    nerd-fonts.ubuntu-sans
    # Terminial Experience
    starship unstable.atuin fzf
    zoxide eza bat ripgrep duf delta fd
    btop yazi unstable.fastfetch
    # Dev
    croc tio rclone
    unstable.zellij
    unstable.neovim tree-sitter
    # Documentation
    gh unstable.lazygit
    tlrc cheat
    doxygen natural-docs
    hledger

    # # optional
    # lazydocker
    # jqp yq
    # scriptisto hyperfine
    # presenterm
    # carapace # needs to mature a lot
    # mprocs pandoc
  ];

  systemd.user.sessionVariables = {
    EDITOR = "nvim";
    FZF_DEFAULT_OPTS = "--ansi";
    STARSHIP_CONFIG = "${config.xdg.configHome}/starship/starship.toml";
    ATUIN_HOME = "${config.xdg.dataHome}/atuin";
    ATUIN_CONFIG_DIR = "${config.xdg.configHome}/atuin";
    LEDGER_FILE = "${config.xdg.userDirs.documents}/Obsidian/Finances/finances.journal";
  };

  systemd.user.services.kanata = {
    Unit = {
      Description = "keyboard remapper";
      PartOf = [ "graphical-session.target" ];
      ConditionPathExists = "%E/kanata/config.kbd";
    };
    Service = {
      Type = "simple";
      ExecStart = "${pkgs.kanata}/bin/kanata --cfg %E/kanata/config.kbd";
      Restart = "on-failure";
      RestartSec = "2s";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  systemd.user.services.opencode = {
    Unit = {
      Description = "opencode doesn't start background server after boot";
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
}
