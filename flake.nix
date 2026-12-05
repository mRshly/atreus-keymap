{
  description = "Keyboardio Atreus firmware and Apple silicon development shell";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/478c8314389ef60a6286b825d8ab363ab62f73bd";

  outputs = { nixpkgs, ... }:
    let
      system = "aarch64-darwin";
      pkgs = nixpkgs.legacyPackages.${system};
      unpack = { name, url, sha256, strip ? 1 }:
        pkgs.runCommand name {
          archive = pkgs.fetchurl { inherit url sha256; };
          nativeBuildInputs = [ pkgs.bzip2 pkgs.gzip pkgs.xz ];
        } ''
          mkdir -p "$out"
          tar -xf "$archive" --strip-components=${toString strip} -C "$out"
        '';

      board = unpack {
        name = "keyboardio-avr-1.99.9";
        url = "https://media.githubusercontent.com/media/keyboardio/boardsmanager/main/builds/Kaleidoscope-avr-1.99.9.tar.bz2";
        sha256 = "5f93a35f1b34999183f523e00a7312a32fb151f2e429cd0fd44a5e427b5d5e06";
      };
      avr = unpack {
        name = "arduino-avr-gcc-7.3.0-darwin-arm64";
        url = "https://github.com/PaulStoffregen/toolchain-avr/releases/download/firsttry/first_try_apple_silicon.tar.xz";
        sha256 = "29e64ae013c755c91f5fcfbe2974394a64dccb00c11db5b69c4dea3b406f0ef4";
        strip = 0;
      };
      cli = unpack {
        name = "arduino-cli-1.6.0-darwin-arm64";
        url = "https://downloads.arduino.cc/arduino-cli/arduino-cli_1.6.0_macOS_ARM64.tar.gz";
        sha256 = "dc70f037fcbc8e7add892282bed5bab5eac317ff00bf0dd2f21e4a8e1d338a1c";
        strip = 0;
      };
      ctags = unpack {
        name = "arduino-ctags-5.8-arduino12";
        url = "https://downloads.arduino.cc/tools/ctags/ctags-5.8-arduino12-darwin_arm64.tar.gz";
        sha256 = "bd6c405d7aff6e9af936563869558b701dfc140385551ad88ac21d8640248145";
      };
      serialDiscovery = unpack {
        name = "arduino-serial-discovery-1.5.2";
        url = "https://downloads.arduino.cc/discovery/serial-discovery/serial-discovery_v1.5.2_macOS_ARM64.tar.gz";
        sha256 = "ab85fcd0f14207d97e9095831ce2ddc45718952b125a617695dd190a6a94272f";
      };
      mdnsDiscovery = unpack {
        name = "arduino-mdns-discovery-1.1.0";
        url = "https://downloads.arduino.cc/discovery/mdns-discovery/mdns-discovery_v1.1.0_macOS_ARM64.tar.gz";
        sha256 = "f6a221b01024f15de3370a6f3a7efe75f3ac745aef4d8cbb623ddbd57b13526c";
      };

      compile = pkgs.writeShellScriptBin "atreus-compile" ''
        set -euo pipefail

        sketch="$PWD/Atreus.ino"
        work=$(mktemp -d)
        trap 'rm -rf "$work"' EXIT
        work=$(cd "$work" && pwd -P)
        export TMPDIR="$work"

        output="''${1:-$PWD/build}"
        if [[ "$output" == --check ]]; then
          output="$work/output"
        fi

        export ARDUINO_DIRECTORIES_DATA="$work/data"
        export ARDUINO_DIRECTORIES_USER="$work/user"
        export ARDUINO_DIRECTORIES_DOWNLOADS="$work/downloads"
        export ARDUINO_BUILD_CACHE_PATH="$work/cache"
        export ARDUINO_METRICS_ENABLED=false
        export ARDUINO_UPDATER_ENABLE_NOTIFICATION=false

        # Arduino requires the sketch name to match its parent directory.
        tools="$work/data/packages/builtin/tools"
        mkdir -p "$work/Atreus" "$work/user/hardware/keyboardio/avr" \
          "$tools/serial-discovery/1.5.2" "$tools/mdns-discovery/1.1.0"
        cp "$sketch" "$work/Atreus/Atreus.ino"
        cp -R ${board}/. "$work/user/hardware/keyboardio/avr/"
        cp -R ${serialDiscovery}/. "$tools/serial-discovery/1.5.2/"
        cp -R ${mdnsDiscovery}/. "$tools/mdns-discovery/1.1.0/"
        chmod -R u+w "$work/user" "$tools"
        printf '%s\n' '{"packages":[]}' > "$work/data/package_index.json"
        printf '%s\n' '{"libraries":[]}' > "$work/data/library_index.json"

        status=0
        ${cli}/arduino-cli compile --fqbn keyboardio:avr:keyboardio_atreus \
          --warnings more --no-color --build-path "$work/build" --output-dir "$output" \
          --build-property 'compiler.path=${avr}/bin/' \
          --build-property 'tools.ctags.path=${ctags}' \
          "$work/Atreus" > "$work/compile.log" 2>&1 || status=$?

        # Show the working-copy path so Neovim can jump to diagnostics.
        while IFS= read -r line || [[ -n "$line" ]]; do
          printf '%s\n' "''${line//"$work/Atreus/Atreus.ino"/"$sketch"}"
        done < "$work/compile.log"
        exit "$status"
      '';

      firmware = pkgs.runCommand "atreus-firmware" { } ''
        cp ${./Atreus.ino} Atreus.ino
        ${compile}/bin/atreus-compile "$out"
      '';
    in {
      packages.${system} = { inherit firmware; default = firmware; };
      apps.${system}.compile = {
        type = "app";
        program = "${compile}/bin/atreus-compile";
        meta.description = "Compile the working copy of Atreus.ino into build/";
      };
      devShells.${system}.default = pkgs.mkShell {
        packages = [ compile pkgs.gnumake ];
      };
    };
}
