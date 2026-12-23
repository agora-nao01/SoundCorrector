# ASUS (ExpertBook, ZenBook, ROG)

ASUS is fifth on the list: new **ExpertBook** and **ROG** laptops with Realtek ALC294/ALC3288 and Cirrus CS35L41.

## Common problems

- **ExpertBook P3 (AMD, ALC3288/ALC294)**: internal speakers are mute; HDMI and Bluetooth work; the board *quirk* only arrived in kernel 6.17.
- **ZenBook internal microphone**: wrong microphone pins (`alc256-asus-mic`).
- **ALC255 on ASUS**: `alc255-asus`.
- **ROG/ZenBook with CS35L41**: the amplifier does not turn on with an old kernel.

## What this folder does

Tries, in order:

1. `options snd-hda-intel model=alc256-asus-mic`
2. `model=alc255-asus`
3. `model=asus-zenbook`
4. `model=generic`
5. `options snd-intel-dspcfg dsp_driver=1`

Right away: unmutes the mixer, restarts PipeWire and selects the speaker output.

## Tip

Updating the kernel (6.17+) is the most likely path for recent ExpertBook/ROG models.

## Sources

- Launchpad 2133791: ASUS ExpertBook P3 PM3406CKA no sound (quirk in kernel 6.17) — https://bugs.launchpad.net/ubuntu/+source/alsa-driver/+bug/2133791
- Model names: `Documentation/sound/hd-audio/models.rst` (`alc255-asus`, `alc256-asus-mic`, `asus-zenbook`)
