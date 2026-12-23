# brands/lenovo/fix.sh - fixes for Lenovo (IdeaPad, ThinkPad, Legion).

BRAND_NAME="Lenovo (IdeaPad / ThinkPad / Legion)"
BRAND_CODECS="Realtek ALC257, ALC287, ALC294 + Cirrus CS35L41 amplifiers"
BRAND_SUMMARY="New IdeaPad and Legion: speakers are mute; intermittent failures from power saving."

brand_build_candidates() {
  BRAND_NOTE="In many cases the final fix is a newer kernel (6.17+) with the board quirk. Here we first try to stop the amplifier from sleeping and then the driver models."
  CANDIDATES=(
    "options snd-hda-intel power_save=0"
    "options snd-hda-intel model=lenovo-spk-noise"
    "options snd-hda-intel model=alc294-lenovo-mic"
    "options snd-hda-intel model=generic"
    "options snd-intel-dspcfg dsp_driver=1"
  )
}

brand_quirk_line() {
  echo "options snd-hda-intel model=$1"
}

brand_fix_now() {
  local card="${1:-0}"
  disable_power_save_now
  general_audio "$card"
}
