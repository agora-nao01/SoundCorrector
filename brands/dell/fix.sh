# brands/dell/fix.sh - fixes for Dell (Inspiron, Vostro, XPS, Latitude).

BRAND_NAME="Dell (Inspiron / Vostro / XPS / Latitude)"
BRAND_CODECS="Realtek ALC255, ALC295, ALC298, ALC3204"
BRAND_SUMMARY="Headset not detected, subwoofer with no control, speakers are mute."

brand_build_candidates() {
  BRAND_NOTE="On Dell laptops the common problem is the headset jack or the speaker volume. Test the options in order."
  CANDIDATES=(
    "options snd-hda-intel model=alc295-disable-dac3"
    "options snd-hda-intel model=dell-headset-multi"
    "options snd-hda-intel model=alc298-spk-volume"
    "options snd-hda-intel model=generic"
    "options snd-intel-dspcfg dsp_driver=1"
  )
}

brand_quirk_line() {
  echo "options snd-hda-intel model=$1"
}

brand_fix_now() {
  local card="${1:-0}"
  unmute_mixer "$card"
  restart_pipewire
  set_default_output
}
