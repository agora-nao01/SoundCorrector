# brands/hp/fix.sh - fixes for HP (Envy, Pavilion, Spectre, EliteBook).

BRAND_NAME="HP (Envy / Pavilion / Spectre / EliteBook)"
BRAND_CODECS="Realtek ALC245, ALC274, ALC295 + Cirrus CS35L41"
BRAND_SUMMARY="Envy/Pavilion with CS35L41: speakers are mute; mute LEDs stay off."

brand_build_candidates() {
  BRAND_NOTE="CS35L41 amplifiers turn on only on recent kernels (6.17+ on many Envy models). If attempt 1 fails, update the kernel and test again."
  CANDIDATES=(
    "options snd-hda-intel power_save=0"
    "options snd-hda-intel model=hp-gpio-led"
    "options snd-hda-intel model=hp-gpio4"
    "options snd-hda-intel model=alc295-hp-x360"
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
