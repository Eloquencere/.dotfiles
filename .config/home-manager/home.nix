{ config, pkgs, lib, unstable, username, ... }:
{
    home.username = username;
    home.homeDirectory = "/home/${username}";
    home.stateVersion = "26.05"; # Please check HM release notes before changing this number

    news.display = "silent";

    systemd.user.sessionVariables = {
      FZF_DEFAULT_OPTS = "--ansi";
      STARSHIP_CONFIG = "${config.xdg.configHome}/starship/starship.toml";
      ATUIN_HOME = "${config.xdg.dataHome}/atuin";
      ATUIN_CONFIG_DIR = "${config.xdg.configHome}/atuin";
    };

    imports = [
        ./dconf.nix
    ];

    home.packages = with pkgs; [
        nerd-fonts.ubuntu-sans
        xdotool
        starship unstable.atuin zoxide

        zoxide eza fd bat ripgrep duf delta
        fzf croc mprocs
        rclone

        unstable.neovim tree-sitter
        gh unstable.lazygit

        # Documentation
        tlrc cheat
        doxygen natural-docs
        hledger


        # # optional
        # lazydocker
        # jqp yq
        # scriptisto hyperfine
        # presenterm
        # carapace # needs to mature a lot
        # pandoc
    ];

    # Nerd Fonts for terminal icons (Starship, etc.)
    fonts.fontconfig.enable = true;

    systemd.user.services.kanata = {
        Unit = {
            Description = "Kanata keyboard remapper";
        };
        Service = {
            Type = "simple";
            ExecStart = "${pkgs.kanata}/bin/kanata --cfg %h/.config/kanata/config.kbd";
            Restart = "on-failure";
            RestartSec = "2s";
        };
        Install = {
            WantedBy = [ "default.target" ];
        };
    };

    # opencode doesn't start server after boot
    systemd.user.services.opencode = {
        Unit = {
            Description = "opencode background server";
            StartLimitIntervalSec = 0;
        };
        Service = {
            Type = "simple";
            ExecStart = "%h/.local/share/mise/shims/opencode serve --service";
            Restart = "on-failure";
            RestartSec = "5s";
        };
        Install = {
            WantedBy = [ "default.target" ];
        };
    };
}

