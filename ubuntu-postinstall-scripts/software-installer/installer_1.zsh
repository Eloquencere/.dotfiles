#!/bin/zsh

# NOTE: Create a .zshenv

cd "$(dirname "${(%):-%x}")" # change to script location
sudo -v

echo "Welcome to the *Ubuntu 26.04 LTS* installer :)"

gsettings set org.gnome.settings-daemon.plugins.power idle-dim false
gsettings set org.gnome.desktop.session idle-delay 0
gsettings set org.gnome.desktop.background picture-uri-dark "file://$HOME/.dotfiles/wallpapers/Noble-Numbat-Mascot.jpeg"
gsettings set org.gnome.desktop.background picture-options 'zoom'

sudo nala full-upgrade -y
cd ~/.dotfiles/ && stow . && cd -

# Browser
name='brave-browser'
sudo curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg
sudo curl -fsSLo /etc/apt/sources.list.d/brave-browser-release.sources https://brave-browser-apt-release.s3.brave.com/brave-browser.sources
sudo nala install --update -y $name
xdg-settings set default-web-browser $name.desktop
xdg-mime default $name.desktop x-scheme-handler/mailto
$name &

# Ghostty
sudo add-apt-repository -y ppa:mkasberg/ghostty-ubuntu
sudo nala install -y ghostty
mkdir -p $HOME/.local/share/applications
sed 's/ --gtk-single-instance=true//' /usr/share/applications/com.mitchellh.ghostty.desktop \
  > $HOME/.local/share/applications/com.mitchellh.ghostty.desktop
update-desktop-database $HOME/.local/share/applications

# Docker
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
printf '%s\n' \
  'Types: deb' \
  'URIs: https://download.docker.com/linux/ubuntu' \
  "Suites: $(. /etc/os-release && echo ${UBUNTU_CODENAME:-$VERSION_CODENAME})" \
  'Components: stable' \
  "Architectures: $(dpkg --print-architecture)" \
  'Signed-By: /etc/apt/keyrings/docker.asc' \
  | sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null
sudo nala install --update -y docker-ce docker-ce-cli containerd.io docker-compose-plugin freerdp3-x11
sudo usermod -aG docker $USER

curl -fsSL https://pkgs.tailscale.com/stable/ubuntu/resolute.noarmor.gpg \
  | sudo tee /usr/share/keyrings/tailscale-archive-keyring.gpg >/dev/null
curl -fsSL https://pkgs.tailscale.com/stable/ubuntu/resolute.tailscale-keyring.list \
  | sudo tee /etc/apt/sources.list.d/tailscale.list
sudo nala install --update -y tailscale

# VSCode
curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | sudo gpg --dearmor --yes -o /usr/share/keyrings/microsoft.gpg
printf '%s\n' \
  'Types: deb' \
  'URIs: https://packages.microsoft.com/repos/code' \
  'Suites: stable' \
  'Components: main' \
  "Architectures: $(dpkg --print-architecture)" \
  'Signed-By: /usr/share/keyrings/microsoft.gpg' \
  | sudo tee /etc/apt/sources.list.d/vscode.sources > /dev/null
sudo nala install --update -y code

# OnlyOffice
curl -fsSL https://download.onlyoffice.com/GPG-KEY-ONLYOFFICE | sudo gpg --dearmor --yes -o /usr/share/keyrings/onlyoffice.gpg
printf '%s\n' \
  'Types: deb' \
  'URIs: https://download.onlyoffice.com/repo/debian' \
  'Suites: squeeze' \
  'Components: main' \
  'Signed-By: /usr/share/keyrings/onlyoffice.gpg' \
  | sudo tee /etc/apt/sources.list.d/onlyoffice.sources > /dev/null
sudo nala install --update -y onlyoffice-desktopeditors

# Zotero
curl -sL https://raw.githubusercontent.com/retorquere/zotero-pkg/master/install.sh | sudo bash
sudo nala install --update -y zotero

# Mise
sudo add-apt-repository -y ppa:jdxcode/mise
sudo nala install -y mise

sudo add-apt-repository -y ppa:git-core/ppa

APPLICATIONS_APT=(
    "gdb" "valgrind" "strace"
    "gnome-shell-extension-manager" "bleachbit"
    "ffmpeg"
    # Virtual machine
    "virt-manager" "qemu-system-x86" "qemu-utils" "libvirt-daemon-system" "libvirt-clients" "bridge-utils"
    # Data Recovery
    "testdisk" "timeshift"
)
sudo nala install -y "${APPLICATIONS_APT[@]}"

# Perf Improvement
echo 'vm.swappiness=10' | sudo tee /etc/sysctl.d/99-swappiness.conf

sudo nala install -y gufw
sudo ufw --force enable
sudo ufw allow 1714:1764/tcp
sudo ufw allow 1714:1764/udp
mkdir -p $HOME/Transfers/GSConnect

# Only keep curr & prev versions of a snap pkg 
sudo snap set system refresh.retain=2

OFFICE_SOFTWARE_SNAP=(
    "notion-desktop" # Not available elsewhere
    "surfshark"      # kill switch not in flatpak
    "drawio"         # flatpak is not official
)
sudo snap install "${OFFICE_SOFTWARE_SNAP[@]}"

# Games
echo 'ntsync' | sudo tee /etc/modules-load.d/ntsync.conf
echo 'KERNEL=="ntsync", MODE="0660", TAG+="uaccess"' \
  | sudo tee /etc/udev/rules.d/99-ntsync.rules
mkdir -p ~/Games/{Manual,Ryujinx}
GAMES_NALA=(
    gamemode
    steam
    # # Optional
    # gnome-chess
    # gnome-sudoku
    # gnome-mahjongg
    # gnome-mines
    # gmult
)
sudo nala install -y "${GAMES_NALA[@]}"
GAMES_FLATPAK=(
    "com.discordapp.Discord"
    "com.heroicgameslauncher.hgl"
    "io.github.ryubing.Ryujinx"
    # "com.parsecgaming.parsec"
    # # Optional
    # "org.gnome.Crosswords"
)
flatpak install --assumeyes flathub "${GAMES_FLATPAK[@]}"
flatpak override --user --filesystem=~/Downloads --filesystem=~/Games/Manual com.heroicgameslauncher.hgl

# Flatpaks
ADDITIONAL_APPS_FLATPAK=(
    # Office
    "md.obsidian.Obsidian"
    "org.kde.drawy"
    "io.github.Qalculate"
    "org.videolan.VLC"
    "net.epson.epsonscan2"
    "net.ankiweb.Anki"
    # Project Management
    "org.gnome.World.PikaBackup"
    "com.rustdesk.RustDesk"
    # "org.ghidra_sre.Ghidra"
    # "org.jitsi.jitsi-meet" # Jitsi-client
    # System
    # "io.github.totoshko88.RustConn"
)
flatpak install --assumeyes flathub "${ADDITIONAL_APPS_FLATPAK[@]}"

# Gradia
flatpak install --assumeyes flathub be.alexandervanhee.gradia
git clone https://github.com/AlexanderVanhee/gradia-capture.git && \
cd gradia-capture && \
./build.sh -i
cd -
rm -rf gradia-capture

# cpanminus pkg manager for perl - switch to nala
sudo sh -c 'curl -fsSL https://cpanmin.us | perl - App::cpanminus'

# Nixpkg manager
sh <(curl --proto "=https" --tlsv1.2 -L https://nixos.org/nix/install) --daemon --yes

echo "This is the end of installer_1, run installer_2 after a reboot"
sleep 2

# # Wine
# sudo mkdir -pm755 /etc/apt/keyrings
# wget -O - https://dl.winehq.org/wine-builds/winehq.key | sudo gpg --dearmor -o /etc/apt/keyrings/winehq-archive.key -
# sudo wget -NP /etc/apt/sources.list.d/ https://dl.winehq.org/wine-builds/ubuntu/dists/resolute/winehq-resolute.sources
# sudo nala update
# sudo nala install -y --install-recommends winehq-stable

# # Signal
# wget -O- https://updates.signal.org/desktop/apt/keys.asc | gpg --dearmor > signal-desktop-keyring.gpg;
# cat signal-desktop-keyring.gpg | sudo tee /usr/share/keyrings/signal-desktop-keyring.gpg > /dev/null
# echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/signal-desktop-keyring.gpg] https://updates.signal.org/desktop/apt xenial main' |\
#   sudo tee /etc/apt/sources.list.d/signal-xenial.list
# sudo apt update && sudo apt install signal-desktop
# rm -rf signal-desktop-keyring.gpg

# # Docker desktop
# wget -O docker-desktop.deb 'https://desktop.docker.com/linux/main/amd64/docker-desktop-amd64.deb?utm_source=docker&utm_medium=webreferral&utm_campaign=docs-driven-download-linux-amd64'
# sudo nala install -y ./docker-desktop.deb
# rm -f ./docker-desktop.deb

# No release file (On 26.04)
# sudo add-apt-repository -y ppa:ubuntuhandbook1/vlc
# sudo add-apt-repository -y ppa:teejee2008/timeshift
# sudo add-apt-repository -y ppa:ubuntuhandbook1/transmission

