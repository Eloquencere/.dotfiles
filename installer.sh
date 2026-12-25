# Add to instructions
# sudo tailscale up
# sudo tailscale set --operator=$USER
# stow commands
# sudo virsh net-start default
# sudo virsh net-autostart default

distrobox create --yes --name eda-dev --image ubuntu:26.04 --additional-packages "zsh"
distrobox enter eda-dev
sudo apt-get update
sudo apt-get install -y ca-certificates curl wget file lsb-release xauth
# Vivado setup
sudo apt-get install -y libasound2t64 libtinfo6 libncurses6 libncurses-dev
sudo ln -sf /lib/x86_64-linux-gnu/libtinfo.so.6 /usr/lib/x86_64-linux-gnu/libtinfo.so.5
sudo ln -sf /lib/x86_64-linux-gnu/libncurses.so.6 /usr/lib/x86_64-linux-gnu/libncurses.so.5
# Always run installlibs.sh
# don't install cable drivers
distrobox-export --bin /home/eloquencer/Tools/xilinx/2026.1/Vivado/bin/vivado        --export-path /home/eloquencer/.local/bin
distrobox-export --bin /home/eloquencer/Tools/xilinx/2026.1/Vivado/bin/xsim          --export-path /home/eloquencer/.local/bin
distrobox-export --bin /home/eloquencer/Tools/xilinx/2026.1/Vivado/bin/xvlog         --export-path /home/eloquencer/.local/bin
distrobox-export --bin /home/eloquencer/Tools/xilinx/2026.1/Vivado/bin/xelab         --export-path /home/eloquencer/.local/bin
distrobox-export --bin /home/eloquencer/Tools/xilinx/2026.1/Vivado/bin/xvhdl         --export-path /home/eloquencer/.local/bin
distrobox-export --bin /home/eloquencer/Tools/xilinx/2026.1/Vivado/bin/bootgen       --export-path /home/eloquencer/.local/bin
# Vitis tools
distrobox-export --bin /home/eloquencer/Tools/xilinx/2026.1/Vitis/bin/vitis          --export-path /home/eloquencer/.local/bin
distrobox-export --bin /home/eloquencer/Tools/xilinx/2026.1/Vitis/bin/vitis_hls      --export-path /home/eloquencer/.local/bin
distrobox-export --bin /home/eloquencer/Tools/xilinx/2026.1/Vitis/bin/vitis_analyzer --export-path /home/eloquencer/.local/bin
distrobox-export --bin /home/eloquencer/Tools/xilinx/2026.1/Vitis/bin/v++            --export-path /home/eloquencer/.local/bin
distrobox-export --bin /home/eloquencer/Tools/xilinx/2026.1/Vitis/bin/xsct           --export-path /home/eloquencer/.local/bin
