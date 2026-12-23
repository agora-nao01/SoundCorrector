# brands/samsung/fix.sh - fixes for Samsung Galaxy Book.

BRAND_NAME="Samsung (Galaxy Book)"
BRAND_CODECS="Realtek ALC298 / ALC256 + MAX98390 or Cirrus CS35L41 amplifiers"
BRAND_SUMMARY="Galaxy Book 3/4/5: internal speakers are mute; headphone, HDMI and Bluetooth work."

brand_build_candidates() {
  BRAND_NOTE="Kernel 6.10+ already has fixes for many Galaxy Book models. Update the kernel first if you can. The amplifiers (MAX98390/CS35L41) need a specific model=... to turn on."
  CANDIDATES=(
    "options snd-hda-intel model=alc298-samsung-amp"
    "options snd-hda-intel model=alc298-samsung-headphone"
    "options snd-hda-intel model=alc256-samsung-headphone"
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
