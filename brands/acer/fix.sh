# brands/acer/fix.sh - fixes for Acer (Aspire, Nitro, Predator).

BRAND_NAME="Acer (Aspire / Nitro / Predator)"
BRAND_CODECS="Realtek ALC255, ALC245 + Cirrus CS35L41"
BRAND_SUMMARY="Aspire: headset microphone and speakers; Predator with CS35L41: subwoofer stuck at 100%."

brand_build_candidates() {
  BRAND_NOTE="On Predator/Nitro with CS35L41, the specific quirk comes with a kernel update. On Aspire models, the models below fix the jack and microphone."
  CANDIDATES=(
    "options snd-hda-intel model=alc255-acer"
    "options snd-hda-intel model=aspire-headset-mic"
    "options snd-hda-intel model=acer-aspire-e1"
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
