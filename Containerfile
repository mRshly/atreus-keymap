FROM docker.io/library/ubuntu:24.04

ENV ARDUINO_DIRECTORIES_DATA=/opt/arduino/data \
    ARDUINO_DIRECTORIES_DOWNLOADS=/tmp/arduino-downloads

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL --retry 3 \
        https://downloads.arduino.cc/arduino-cli/arduino-cli_1.6.0_Linux_ARM64.tar.gz \
        -o /tmp/arduino-cli.tar.gz \
    && printf '%s  %s\n' \
        2ed4e1436bb3be1265966af8eba95dd25e28f3a9f92d0a58d371ed14dbaf550f \
        /tmp/arduino-cli.tar.gz | sha256sum -c - \
    && tar -xzf /tmp/arduino-cli.tar.gz -C /usr/local/bin arduino-cli \
    && rm /tmp/arduino-cli.tar.gz

RUN board_index=https://raw.githubusercontent.com/keyboardio/boardsmanager/master/package_keyboardio_index.json \
    && arduino-cli core update-index --additional-urls "$board_index" \
    && arduino-cli core install keyboardio:avr@1.99.9 --additional-urls "$board_index" \
    && rm -rf "$ARDUINO_DIRECTORIES_DOWNLOADS"

WORKDIR /sketch/Atreus
CMD ["arduino-cli", "compile", "--fqbn", "keyboardio:avr:keyboardio_atreus", "--output-dir", "/output", "/sketch/Atreus"]
