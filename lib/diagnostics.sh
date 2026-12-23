#!/usr/bin/env bash
# lib/diagnostics.sh - read-only diagnostics and sound test.

diagnose() {
  title "Machine summary"
  local brand; brand="$(detect_brand)"
  printf "  %-18s %s\n" "Vendor:" "$(read_dmi sys_vendor)"
  printf "  %-18s %s\n" "Model:" "$(read_dmi product_name)"
  printf "  %-18s %s (BIOS %s)\n" "Board:" "$(read_dmi board_name)" "$(read_dmi bios_version)"
  printf "  %-18s %s\n" "Brand (folder):" "$brand"
  printf "  %-18s %s\n" "Distribution:" "$(. /etc/os-release 2>/dev/null; printf '%s' "${PRETTY_NAME:-unknown}")"
  printf "  %-18s %s\n" "Kernel:" "$(uname -r)"
  local cpu; cpu="$(awk -F': ' '/^model name/ {print $2; exit}' /proc/cpuinfo 2>/dev/null)"
  printf "  %-18s %s\n" "Processor:" "${cpu:-unknown}"

  title "Audio controller (lspci)"
  if command -v lspci >/dev/null 2>&1; then
    local ctrl; ctrl="$(lspci -nn 2>/dev/null | grep -iE 'audio|multimedia' || true)"
    if [ -n "$ctrl" ]; then printf '%s\n' "$ctrl" | sed 's/^/  /'; else info "No PCI audio controller found."; fi
  else
    info "lspci is not installed (pciutils package)."
  fi

  title "ALSA cards and codecs"
  local cards=""
  [ -r /proc/asound/cards ] && cards="$(cat /proc/asound/cards 2>/dev/null)"
  if [ -n "$cards" ]; then
    printf '%s\n' "$cards" | sed 's/^/  /'
  else
    warn "No sound card in /proc/asound/cards. The output may be 'Dummy Output'."
  fi
  local f
  for f in /proc/asound/card*/codec*; do
    [ -f "$f" ] || continue
    printf "  %-18s %s\n" "$(basename "$f"):" "$(head -1 "$f" 2>/dev/null)"
  done
  local acpi; acpi="$(ls /sys/bus/acpi/devices 2>/dev/null | grep -iE 'ESSX|10EC' | tr '\n' ' ')"
  [ -n "$acpi" ] && printf "  %-18s %s\n" "ACPI (audio):" "$acpi"

  title "Loaded sound modules"
  lsmod 2>/dev/null | awk 'NR>1 && $1 ~ /^(snd|sof)/ {printf "  %-30s %s\n", $1, $3}' | head -30

  title "Options already written in /etc/modprobe.d"
  local mods; mods="$(grep -rHsE '^[[:space:]]*(options|blacklist)[[:space:]].*(snd|sof|es83)' /etc/modprobe.d/ 2>/dev/null || true)"
  if [ -n "$mods" ]; then printf '%s\n' "$mods" | sed 's/^/  /'; else info "No custom sound options."; fi
  if [ -f "$MODPROBE_FILE" ]; then
    ok "SoundCorrector already wrote: $(grep -v '^#' "$MODPROBE_FILE" | tr '\n' ' ')"
  fi

  title "Sound server (PipeWire/PulseAudio)"
  local default_sink=""
  if command -v pactl >/dev/null 2>&1; then
    default_sink="$(timeout 5 pactl get-default-sink 2>/dev/null || true)"
    info "Default output: ${default_sink:-unavailable}"
    local outputs; outputs="$(timeout 5 pactl list cards 2>/dev/null | grep -iE 'analog-output|profile|available' | sed 's/^[[:space:]]*/  /' | head -15 || true)"
    if [ -n "$outputs" ]; then printf '%s\n' "$outputs"; else info "No card is seen by the sound server."; fi
  else
    info "pactl is not installed (pulseaudio-utils or pipewire-bin package)."
  fi

  title "SOF firmware and UCM"
  local tplg=/lib/firmware/intel/sof-tplg
  if [ -d "$tplg" ]; then
    printf "  %-18s %s\n" "ES83xx topologies:" "$(ls "$tplg" 2>/dev/null | grep -c 'es83') file(s) in $tplg"
  else
    warn "Folder $tplg not found. Install the SOF firmware package (e.g. firmware-sof-signed)."
  fi
  if [ -d /usr/share/alsa/ucm2/Intel/sof-essx8336 ]; then
    printf "  %-18s %s\n" "ES8336 UCM:" "/usr/share/alsa/ucm2/Intel/sof-essx8336 ($(ls /usr/share/alsa/ucm2/Intel/sof-essx8336 2>/dev/null | tr '\n' ' '))"
  fi

  title "Suggestion for brand $brand"
  case "$brand" in
    positivo) info "Read brands/positivo/README.md. Then run: sudo ./SoundCorrector fix" ;;
    samsung)  info "Read brands/samsung/README.md. Galaxy Book often needs a newer kernel and a specific model= value." ;;
    lenovo)   info "Read brands/lenovo/README.md. Then run: sudo ./SoundCorrector fix" ;;
    hp)       info "Read brands/hp/README.md. Then run: sudo ./SoundCorrector fix" ;;
    dell)     info "Read brands/dell/README.md. Then run: sudo ./SoundCorrector fix" ;;
    acer)     info "Read brands/acer/README.md. Then run: sudo ./SoundCorrector fix" ;;
    asus)     info "Read brands/asus/README.md. Then run: sudo ./SoundCorrector fix" ;;
    *)        info "No dedicated folder for this brand. Run: sudo ./SoundCorrector fix (uses generic options)." ;;
  esac

  if printf '%s' "$default_sink" | grep -qi "null"; then
    warn "The default output is '$default_sink': the system is not using a real sound card."
  fi
}

test_sound() {
  local card="${1:-0}"
  title "Sound test (card $card)"
  local wav=/usr/share/sounds/alsa/Front_Center.wav
  if command -v aplay >/dev/null 2>&1 && [ -f "$wav" ]; then
    info "Playing $wav ..."
    if aplay -q -D "plughw:$card" "$wav" 2>/dev/null; then
      ok "The test finished without error. Did you hear the sound?"
    else
      warn "aplay could not play the file. See the diagnostics."
    fi
  elif command -v speaker-test >/dev/null 2>&1; then
    info "Playing a test tone for a few seconds..."
    if timeout 6 speaker-test -q -t wav -c 2 -l 1 -D "plughw:$card" >/dev/null 2>&1; then
      ok "The test finished without error. Did you hear the sound?"
    else
      warn "speaker-test could not play."
    fi
  else
    warn "Install alsa-utils to get aplay and speaker-test."
  fi
  info "If you heard nothing: run './SoundCorrector fix' and reboot."
  info "If you already applied the fix, try the next option: './SoundCorrector next'."
}
