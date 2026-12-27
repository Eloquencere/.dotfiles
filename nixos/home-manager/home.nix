{ config, pkgs, unstable, hermes-agent, ... }:
{
  home.stateVersion = "26.11";
  news.display = "silent";

  imports = [
    hermes-agent.homeManagerModules.default
    ./dconf.nix
  ];

  programs.hermes-agent.enable = true;
  services.hermes-agent = {
    enable = true;
    gateway.enable = true;
  };
  
  home.packages = with pkgs; [
    # Terminal
    starship atuin zoxide
    # CLI
    eza fd bat ripgrep duf delta fzf
    croc gh lazygit tio
    mise
    # Documentation
    tlrc cheat
    doxygen natural-docs
    hledger
    # Online accounts
    rclone
    # Apps
    zotero notion-app-enhanced obsidian
    drawio anki-bin discord kicad
    # Editors
    vscode tree-sitter

    
    # # optional
    # lazydocker
    # jq jqp yq
    # scriptisto hyperfine
    # presenterm
    # carapace # needs to mature a lot
    # pandoc mprocs
  ];
  systemd.user.sessionVariables = {
    FZF_DEFAULT_OPTS = "--ansi";
    STARSHIP_CONFIG = "${config.xdg.configHome}/starship/starship.toml";
    ATUIN_HOME = "${config.xdg.dataHome}/atuin";
    ATUIN_CONFIG_DIR = "${config.xdg.configHome}/atuin";
    HERMES_HOME = "${config.home.homeDirectory}/.hermes";
  };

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
