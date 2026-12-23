# brands/asus/fix.sh - fixes for ASUS (ExpertBook, ZenBook, ROG).

BRAND_NAME="ASUS (ExpertBook / ZenBook / ROG)"
BRAND_CODECS="Realtek ALC255, ALC256, ALC294, ALC3288 + Cirrus CS35L41"
BRAND_SUMMARY="New ExpertBook/ROG: internal speakers are mute; weak internal microphone."

brand_build_candidates() {
  BRAND_NOTE="Recent ExpertBook and ROG models get a new quirk with each kernel version. If the attempts fail, update the kernel (6.17+) and try again."
  CANDIDATES=(
    "options snd-hda-intel model=alc256-asus-mic"
    "options snd-hda-intel model=alc255-asus"
    "options snd-hda-intel model=asus-zenbook"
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
