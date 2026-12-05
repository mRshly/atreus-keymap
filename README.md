# Keyboardio Atreus Keymaps

This is my Atreus keymaps.

Base `.ino` file is from [Keyboardio/Kaleidoscope](https://github.com/keyboardio/Kaleidoscope/blob/master/examples/Devices/Keyboardio/Atreus/Atreus.ino) .

## Build the firmware

Choose a build route and run it from the repository root. Both write the
firmware to `build/Atreus.ino.hex`.

### Nix on Apple silicon

```sh
nix run .#compile
```

### Podman on ARM64 Linux

Make sure the Podman machine is running if you are on macOS.

```sh
podman build --platform linux/arm64 -t atreus-builder .
mkdir -p build
podman run --rm --platform linux/arm64 \
  -v "$PWD/Atreus.ino:/sketch/Atreus/Atreus.ino:ro" \
  -v "$PWD/build:/output" \
  atreus-builder
```

Rerun `podman run` after editing the sketch and rebuild the image when the
toolchain changes.

For editor checks, backups, and flashing, see the [Atreus firmware guide](docs/atreus-firmware.md).

## File layout

```text
.
├── .editorconfig                  # Arduino indentation for Neovim and other editors
├── .gitignore
├── .nvim.lua                      # Neovim compiler and Quickfix settings
├── Atreus.ino                     # Atreus keymap and firmware settings
├── Containerfile                  # ARM64 Podman build environment
├── Makefile                       # Warning-enabled firmware check
├── README.md
├── flake.nix                      # Native firmware build and dev shell
├── flake.lock                     # Pinned Nixpkgs input
├── docs/
│   └── atreus-firmware.md         # Build, backup, and flashing instructions
├── build/                         # Local build artifacts, ignored by Git
│   └── Atreus.ino.hex              # Firmware to select in Chrysalis
└── backup/                        # Local device backups, ignored by Git
    ├── atreus-before.flash.bin     # Firmware read from the keyboard
    └── atreus-before.eeprom.bin    # Settings read from the keyboard
```
