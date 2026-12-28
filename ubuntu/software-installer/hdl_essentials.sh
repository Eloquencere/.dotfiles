#!/usr/bin/env bash


sudo snap install logisim-evolution-snapcraft
sudo nala install -y cpanm

sudo usermod --append --groups dialout "$USER"
cpanm --sudo Verilog::Std

# # export PYTHONPATH=$(python3 -c "import site; print(site.getsitepackages()[0])"):$PYTHONPATH
# # https://github.com/cocotb/cocotb/wiki/Further-Resources#extension-modules-cocotbext

# Maybe never
# pip install drawpyo python-statemachine[diagrams,io] xilinx-language-server

