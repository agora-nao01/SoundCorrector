# brands/generic/fix.sh - generic fixes for brands without their own folder.

BRAND_NAME="Generic (other brands)"
BRAND_CODECS="Realtek HD Audio in general, Intel SOF, Everest ES8336 (Huawei and others)"
BRAND_SUMMARY="Dummy Output, mute output or missing microphone on brands without their own folder."

brand_build_candidates() {
  BRAND_NOTE="No specific fix for this brand. We try the older driver path and a generic model. If the log shows Everest ES8336, use: --brand positivo."
  CANDIDATES=(
    "options snd-hda-intel model=generic"
    "options snd_hda_intel dmic_detect=0"
    "options snd-intel-dspcfg dsp_driver=1"
    "options snd-hda-intel power_save=0"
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
