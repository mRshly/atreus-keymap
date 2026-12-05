# Build, back up, and flash the Atreus

On Apple silicon, build natively with Nix or in an ARM64 Linux container with
Podman. Both routes use Keyboardio AVR `1.99.9` and target the same Atreus board.
AVRDUDE and Chrysalis run on macOS, where they can access the Atreus over USB.

## Build with Nix on Apple silicon

From the repository root, run one of these commands:

| Command | Firmware file |
| --- | --- |
| `nix build` or `nix build .#firmware` | `result/Atreus.ino.hex` |
| `nix run .#compile` | `build/Atreus.ino.hex` |

`nix build` packages the sketch from the flake input. `nix run .#compile`
compiles the sketch in the working directory. The flake targets
`aarch64-darwin`. It pins Arduino CLI `1.6.0` and Paul Stoffregen's experimental
native build of the Arduino AVR-GCC `7.3.0` toolchain.

## Build with Podman

Start your Podman machine if it is stopped. From the repository root, build the
image once. The [Containerfile](../Containerfile) pins Arduino CLI `1.6.0` and
the Keyboardio AVR board package `1.99.9`.

```sh
podman build --platform linux/arm64 -t atreus-builder .
```

Run the image to compile the current `Atreus.ino`, including uncommitted edits.
The sketch is mounted read-only and the output is written to `build/`.

```sh
mkdir -p build
podman run --rm --platform linux/arm64 \
  -v "$PWD/Atreus.ino:/sketch/Atreus/Atreus.ino:ro" \
  -v "$PWD/build:/output" \
  atreus-builder
```

After editing the keymap, rerun the compile command. Rebuild the image when the
toolchain changes. The file to flash is `build/Atreus.ino.hex`.

## Check the sketch while editing

Run `nix develop --command make check` to check the saved sketch natively on
Apple silicon. Outside the Nix shell, `make check` uses the local Podman image.
Use `make check-podman` to select Podman explicitly. Both checks enable
AVR-GCC's `-Wall` warnings and build in temporary storage.

In Neovim, enable `vim.opt.exrc = true` in your user configuration. Open
`.nvim.lua`, review it, and run `:trust`. From the repository root, open
`Atreus.ino` with `nix develop --command nvim Atreus.ino` for native checks or
with `nvim Atreus.ino` for Podman checks. Use `:write` followed by `:make!` to
check the saved buffer. Open the Quickfix list with `:copen` and press Enter on
a diagnostic to jump to its location.

## Back up the current keyboard

Flash contains the running firmware, including the compiled-in keymap and
Chord definitions. EEPROM contains settings such as custom layers. Save both
before flashing so you have the files needed to restore the previous setup.
The `backup/` directory is ignored by Git. Archive any earlier `atreus-before`
files before running the command again, since AVRDUDE will overwrite them.

1. From the repository root, run `mkdir -p backup`. On macOS, make AVRDUDE
   available in your shell. With Nix, run `nix shell nixpkgs#avrdude` before
   entering bootloader mode.
2. Disconnect the keyboard in Chrysalis. Unplug the Atreus, then hold the
   physical bottom-left Esc key while plugging it back in. [Keyboardio's
   bootloader instructions](https://community.keyboard.io/t/error-flashing-atreus-firmware-avrdude-butterfly-recv-programmer-is-not-responding/4151/2)
3. Run `avrdude -P '?s'` and find the `/dev/cu.usbmodem...` path on the line for
   `usb:1209:2302`. The normal firmware uses `1209:2303`. The path below is the
   one observed during verification. Substitute the path shown on your Mac.

   ```sh
   avrdude -p atmega32u4 -c avr109 -b 57600 -P /dev/cu.usbmodematreus1 -n -A \
     -U flash:r:backup/atreus-before.flash.bin:r \
     -U eeprom:r:backup/atreus-before.eeprom.bin:r
   ```

4. Confirm that the read succeeded and that the Flash and EEPROM backups are
   32,768 and 1,024 bytes respectively.

To use Nix and run AVRDUDE in one command, prefix `avrdude` with
`nix shell nixpkgs#avrdude --command` so that `-p` and the other options reach
AVRDUDE. [Nix shell reference](https://nix.dev/manual/nix/2.18/command-ref/new-cli/nix3-shell)

## Flash with Chrysalis

1. Reconnect to the Atreus in [Chrysalis](https://chrysalis.keyboard.io/)
   from a Chromium-based browser.
2. Open **Firmware Update**, select the `Atreus.ino.hex` from your build, and
   make sure **Factory reset** is off to preserve the EEPROM settings.
   Follow the on-screen Esc instructions to start the update. [Keyboardio's
   firmware update instructions](https://shop.keyboard.io/pages/atreus-getting-started)
3. After reconnecting, check normal typing, layer switching, and the Chords
   you use.

If the new firmware fails to start, use Esc while reconnecting to enter the
bootloader again. For a rollback, use only the application portion of the Flash
backup (the first 28,672 bytes) and restore the EEPROM backup with its matching
firmware. The backup and custom firmware upload were verified. Restoring the
old firmware from the backup has yet to be tested. [Kaleidoscope's EEPROM
migration guide](https://kaleidoscope.readthedocs.io/en/latest/customization/eeprom.html)
