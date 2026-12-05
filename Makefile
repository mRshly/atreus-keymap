.PHONY: check check-podman
check:
	@if command -v atreus-compile >/dev/null 2>&1; then \
		atreus-compile --check; \
	else \
		$(MAKE) check-podman; \
	fi

check-podman:
	podman run --rm --platform linux/arm64 \
		-v "$(CURDIR)/Atreus.ino:/sketch/Atreus/Atreus.ino:ro" \
		atreus-builder arduino-cli compile --no-color --warnings more \
		--fqbn keyboardio:avr:keyboardio_atreus /sketch/Atreus
