# brands/positivo/fix.sh - fixes for Positivo laptops.
# Loaded by SoundCorrector. Defines the candidates and the immediate adjustments.

BRAND_NAME="Positivo"
BRAND_CODECS="Everest ES8336/ES8326/ES8316 suite (SOF), Realtek ALC256/ALC269, LPE Audio (Atom)"
BRAND_SUMMARY="Priority: Vision C14/C15, Motion, C4128AP-15 (CG15DP2), N1250 and similar models."

# Find which driver path is active on this laptop.
positivo_path() {
  if lsmod 2>/dev/null | grep -qE '^snd_soc_sof_es8336 '; then echo es8336; return; fi
  if [ -r /proc/asound/cards ] && grep -qiE 'essx83|es8336' /proc/asound/cards 2>/dev/null; then echo es8336; return; fi
  if lsmod 2>/dev/null | grep -qE '^snd_hdmi_lpe_audio '; then echo lpe; return; fi
  if lsmod 2>/dev/null | grep -qE '^snd_hda_intel '; then echo hda; return; fi
  echo none
}

brand_build_candidates() {
  POSITIVO_PATH="$(positivo_path)"
  CANDIDATES=()
  case "$POSITIVO_PATH" in
    es8336)
      BRAND_NOTE="ES8336/ES8326 chip: Linux shows the card, but the speaker stays 'unavailable'. The right quirk value changes by model and kernel; test one option at a time and reboot."
      # Quirk bits: bits 0-3 = SSP, 0x10 = speaker on GPIO1, 0x20 = DMIC,
      # 0x40 = headset jack inverted, 0x80 = headphone GPIO on the other pin.
      CANDIDATES=(
        "options snd_soc_sof_es8336 quirk=0x40"
        "options snd_soc_sof_es8336 quirk=0x10"
        "options snd_soc_sof_es8336 quirk=0x80"
        "options snd_soc_sof_es8336 quirk=0x90"
        "options snd_soc_sof_es8336 quirk=0x00"
        "options snd_soc_sof_es8336 quirk=0x1b0"
        "options snd_soc_sof_es8336 quirk=0x01"
        "options snd_soc_sof_es8336 quirk=0x02"
      )
      ;;
    lpe)
      BRAND_NOTE="Atom laptop with LPE audio (HDMI/DP LPE Audio). LPE often conflicts with analog audio."
      CANDIDATES=(
        "blacklist snd_hdmi_lpe_audio"
        "options snd-intel-dspcfg dsp_driver=1"
        "options snd_soc_sof_es8336 quirk=0x40"
      )
      ;;
    hda)
      BRAND_NOTE="Positivo laptop with a Realtek codec on the older driver (snd_hda_intel). Try the models below."
      CANDIDATES=(
        "options snd-hda-intel model=generic"
        "options snd-hda-intel dmic_detect=0"
        "options snd-intel-dspcfg dsp_driver=1"
      )
      ;;
    *)
      BRAND_NOTE="No known audio driver found. Try loading the older driver (dsp_driver=1) and then the ES8336 quirk."
      CANDIDATES=(
        "options snd-intel-dspcfg dsp_driver=1"
        "options snd_soc_sof_es8336 quirk=0x40"
      )
      ;;
  esac
}

brand_quirk_line() {
  local v="$1"
  case "${POSITIVO_PATH:-es8336}" in
    es8336) echo "options snd_soc_sof_es8336 quirk=$v" ;;
    hda)    echo "options snd-hda-intel model=$v" ;;
    lpe)    echo "options snd-intel-dspcfg dsp_driver=$v" ;;
    *)      echo "options snd_soc_sof_es8336 quirk=$v" ;;
  esac
}

brand_fix_now() {
  local card="${1:-0}"
  if command -v amixer >/dev/null 2>&1; then
    info "Turning on the ES8336/ES8326 codec controls..."
    run amixer -q -c "$card" cset name='Speaker Switch' on 2>/dev/null
    run amixer -q -c "$card" cset name='Headphone Switch' off 2>/dev/null
    run amixer -q -c "$card" cset name='SPKL Playback Volume' 100% 2>/dev/null
    run amixer -q -c "$card" cset name='SPKR Playback Volume' 100% 2>/dev/null
    run amixer -q -c "$card" cset name='DAC Playback Volume' 100% 2>/dev/null
    run amixer -q -c "$card" cset name='Headphone Playback Volume' 100% 2>/dev/null
    # ES8326: use the SPKL/SPKR volume controls for the speaker path.
    run amixer -q -c "$card" cset name='HPVol SPKVol Switch' 3 2>/dev/null
    run amixer -q -c "$card" cset name='DAC Ramp Rate' 8 2>/dev/null
    run amixer -q -c "$card" cset name='ADC Ramp Rate' 8 2>/dev/null
    # Simple controls used on older kernels/distros (community recipe).
    run amixer -q -c "$card" set Speaker on 2>/dev/null
    run amixer -q -c "$card" set Headphone on 2>/dev/null
    run amixer -q -c "$card" set DAC 191 2>/dev/null
    run amixer -q -c "$card" set "PGA1.0 1 Master" 32 2>/dev/null
    run amixer -q -c "$card" set "PGA5.0 5 Master" 32 2>/dev/null
    run amixer -q -c "$card" set "PGA6.0 6 Master" 32 2>/dev/null
    run amixer -q -c "$card" set "PGA7.0 7 Master" 32 2>/dev/null
  else
    warn "amixer is not installed (install alsa-utils)."
  fi
  restart_pipewire
  set_default_output
  return 0
}
