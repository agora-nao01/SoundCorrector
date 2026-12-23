# Generic (brands without their own folder)

Used when the vendor is not Positivo, Samsung, Lenovo, HP, Dell, Acer or ASUS, or when you force `--brand generic`.

## Common problems

- `Dummy Output` in PipeWire/PulseAudio, with no ALSA card.
- New SOF driver (snd-intel-dspcfg) without codec support; the older driver (`snd_hda_intel`) works better.
- Digital microphone (DMIC) causing detection failure (`dmic_detect=0`).
- Amplifier that sleeps (`power_save=0`).
- Huawei MateBook laptops with Everest ES8336: use `--brand positivo` (the ES8336 *quirks* are the same).

## What this folder does

Tries, in order:

1. `options snd-hda-intel model=generic`
2. `options snd_hda_intel dmic_detect=0`
3. `options snd-intel-dspcfg dsp_driver=1`
4. `options snd-hda-intel power_save=0`

Right away: sets `power_save` to 0, unmutes the mixer, restarts PipeWire and selects the speaker output.

## Sources

- ArchWiki: ALSA Troubleshooting — https://wiki.archlinux.org/title/Advanced_Linux_Sound_Architecture/Troubleshooting
- HD-Audio driver documentation — https://docs.kernel.org/sound/hd-audio/notes.html
