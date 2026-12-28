#!/usr/bin/env bash

cd "$(dirname "${BASH_SOURCE[0]}")" || exit # change directory to script location
sudo --validate

latest_tag() {
    local repo="$1"
    curl -fsSL -H 'Accept: application/vnd.github+json' \
        "https://api.github.com/repos/$repo/releases/latest" \
        | sed --quiet 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head --lines=1
}

# AppManager
tag="$(latest_tag kem-a/AppManager)"
curl -fsSLo appmanager.AppImage "https://github.com/kem-a/AppManager/releases/download/$tag/AppManager-${tag#v}-anylinux-x86_64.AppImage"
chmod +x ./appmanager.AppImage && ./appmanager.AppImage

# WinBoat
tag="$(latest_tag TibixDev/winboat)"
curl -fsSLo winboat.AppImage "https://github.com/TibixDev/winboat/releases/download/$tag/winboat-${tag#v}-x86_64.AppImage"
app-manager install ./winboat.AppImage

# GUI setup
open gui_instructions.txt

# KiCAD
tag="$(latest_tag KiCad/kicad-source-mirror)"
version="${tag#v}"
version="${version%.*}"
sudo add-apt-repository -y "ppa:kicad/kicad-$version-releases"
sudo nala install --install-recommends -y kicad

tag="$(latest_tag subhra74/xdm)"
curl -fsSLo xdm-app.deb \
  "https://github.com/subhra74/xdm/releases/download/$tag/xdm-app_${tag#v}_$(dpkg --print-architecture).deb"
sudo nala install -y ./xdm-app.deb
rm -f ./xdm-app.deb

./hdl_essentials.sh
../continual-reference/fetch-oss-cad-suite.sh

nix run github:nix-community/home-manager/release-26.05 -- switch # WARN: upgrade

# Kanata (home-mngr) setup
sudo groupadd --force uinput
echo 'KERNEL=="uinput", MODE="0660", GROUP="uinput", OPTIONS+="static_node=uinput"' \
  | sudo tee /etc/udev/rules.d/99-uinput.rules
sudo udevadm control --reload-rules
sudo udevadm trigger
sudo usermod --append --groups input,uinput "$USER"

# Mise
mise trust; mise install

# Hermes
curl -fsSL https://hermes-agent.nousresearch.com/install.sh | bash -s -- --skip-setup

# Speech to Text
curl -fsSL https://anoma.ly/hex/install-linux.sh | sh
hex

# Improving nautilus
xdg-mime default org.gnome.TextEditor.desktop text/markdown
touch ~/Templates/file
rmdir ~/{Public,Music}
mkdir -p "$HOME/Projects" ~/Transfers/croc
printf '%s\n' \
  "file://$HOME/Downloads" \
  "file://$HOME/Documents" \
  "file://$HOME/Desktop/NCSU" \
  "file://$HOME/Projects" \
  "file://$HOME/Pictures" \
  "file://$HOME/Transfers" \
  >| "$XDG_CONFIG_HOME/gtk-3.0/bookmarks"

# Git
mkdir -p "$XDG_CONFIG_HOME/git"
touch "$XDG_CONFIG_HOME/git/config"
git config --file "$XDG_CONFIG_HOME/git/config" init.defaultBranch main
git config --global core.whitespace error
git config --global core.preloadindex true
git config --global core.pager delta
git config --global delta.navigate true
git config --global delta.dark true
git config --global delta.side-by-side true
git config --global interactive.diffFilter 'delta --color-only'
git config --global diff.colorMoved default
git config --global merge.conflictstyle diff3
read -r -n 1 -p "Would you like to log into your git account (y/N)? " user_choice; echo
if [[ "$user_choice" =~ ^[Yy]$ ]]; then
    git config --global user.name "Eloquencere"
    read -r -p "Email ID: " email
    git config --global user.email "$email"
    echo "you need to login to Github as well"
    gh auth login --scopes project,repo,read:org,gist
    git config --global --replace-all 'credential.https://github.com.helper' ''
    git config --global --add 'credential.https://github.com.helper' '!gh auth git-credential'
    git config --global --replace-all 'credential.https://gist.github.com.helper' ''
    git config --global --add 'credential.https://gist.github.com.helper' '!gh auth git-credential'
fi

BLOAT_SNAP=(
    "thunderbird" "firefox"
)
sudo snap remove --purge "${BLOAT_SNAP[@]}"
sudo nala purge -y "${BLOAT_SNAP[@]}"

BLOAT_APT=(
    "ed" "nano"
    "ptyxis" "deja-dup" "seahorse" "shotwell" "showtime" "file-roller"
    "rhythmbox" "orca" "info" "simple-scan" "transmission-gtk"
    "libreoffice*" "gnome-calculator"
)
sudo nala purge -y "${BLOAT_APT[@]}"

sudo nala install --fix-broken -y
../continual-reference/software_updater.sh

# Clean up
rm -f ~/{.bash*,.profile,.zshrc,.zcompdump,.zprofile}
rm -rf ~/{.atuin,.mozilla}
find ~/.cache -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +

read -r -p "Address all other open windows & Press Enter to reboot and consolidate the installation..."
sudo shutdown --reboot now

# # Doom Emacs
# sudo nala install -y emacs-gtk
# git clone --depth 1 https://github.com/doomemacs/doomemacs ~/.config/emacs
# ~/.config/emacs/bin/doom install
# echo '# Doom Emacs
# export PATH=$XDG_CONFIG_HOME/emacs/bin:$PATH' >> ~/.zprofile

