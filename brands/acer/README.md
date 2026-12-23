# Acer (Aspire, Nitro, Predator)

## Common problems

- **Predator Helios 18 AI (ALC245 + 2x CS35L41)**: subwoofer stuck at 100% and speakers that only show up above 35% volume; needs speaker pins routed to DAC 0x02 and EAPD turned on (HDA verbs).
- **Aspire (ALC255)**: headset microphone does not work (`alc255-acer`, `aspire-headset-mic`).
- **Aspire V5**: `acer-aspire-e1`.
- **Subwoofer on an old Aspire**: `aspire`.

## What this folder does

Tries, in order:

1. `options snd-hda-intel model=alc255-acer`
2. `model=aspire-headset-mic`
3. `model=acer-aspire-e1`
4. `model=generic`
5. `options snd-intel-dspcfg dsp_driver=1`

Right away: unmutes the mixer (including `Auto-Mute Mode`), restarts PipeWire and selects the speaker output.

## Tip

On Predator/Nitro with CS35L41, the fix comes with a new kernel. Fine tuning of the subwoofer uses `hda-verb` (see the Launchpad report).

## Sources

- Launchpad 2156446: Acer Predator Helios 18 AI, ALC245 + CS35L41 — https://bugs.launchpad.net/ubuntu/+source/linux/+bug/2156446
- Model names: `Documentation/sound/hd-audio/models.rst` (`alc255-acer`, `aspire-headset-mic`, `acer-aspire-e1`, `aspire`)
