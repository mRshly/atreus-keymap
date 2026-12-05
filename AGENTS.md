# Repository Guidelines

## Project Structure

- `Atreus.ino` is the Keyboardio Atreus firmware sketch. It contains layer
  definitions, macros, chords, and Kaleidoscope plugin registration.
- `Containerfile` defines the ARM64 Linux toolchain and pins Arduino CLI and
  the Keyboardio AVR board package.
- [docs/atreus-firmware.md](docs/atreus-firmware.md) is the runbook for
  building, backing up the keyboard, and flashing with Chrysalis.
- Keep generated firmware in `build/` and device dumps in `backup/`. Git
  ignores both directories.

## Build Commands

Run from the repository root with the Podman machine running. Build the image
the first time or after changing the toolchain. Run the container after each
keymap change to compile the working copy.

```sh
podman build --platform linux/arm64 -t atreus-builder .
mkdir -p build
podman run --rm --platform linux/arm64 \
  -v "$PWD/Atreus.ino:/sketch/Atreus/Atreus.ino:ro" \
  -v "$PWD/build:/output" \
  atreus-builder
```

The flashable application is `build/Atreus.ino.hex`.

## Coding Style

Use two-space indentation in new C++ blocks and match the surrounding style
when editing existing code. Use uppercase names for layers such as `BASE` and
`FUN`, and follow the `MACRO_*` pattern for macro IDs. Preserve key column
alignment and the `clang-format off/on` markers around `KEYMAPS`. Review layer
IDs and EEPROM compatibility when reordering layers or changing plugins that
store settings.

## Testing

Compile the sketch after firmware changes and run `git diff --check` before
submitting. For hardware validation, follow the backup and flashing runbook,
then check normal typing, layer switching, and the affected chords or macros.
Record which checks ran and whether testing reached the keyboard.

## Commits and Pull Requests

Use short, imperative Conventional Commit subjects with an optional scope,
such as `fix(atreus): adjust chord timing` or `chore(build): update backup paths`.
In a pull request, summarize the behavior or workflow change, link any
relevant issue, and report build and hardware results.
