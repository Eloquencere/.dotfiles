# .dotfiles
dotfile configs for my favourite tools

## Ubuntu scripts

Run the installer scripts directly with bash:

```bash
./ubuntu/software-installer/installer_1.sh
# reboot
./ubuntu/software-installer/installer_2.sh
```

`installer_2.sh` executes the helper scripts directly:

```text
./hdl_essentials.sh
../continual-reference/software_updater.sh
```

Run the weekly updater directly:

```bash
./ubuntu/continual-reference/software_updater.sh
```
