# Dell (Inspiron, Vostro, XPS, Latitude)

## Common problems

- **Headset on the 3.5 mm jack**: headphone microphone does not work (`dell-headset-multi`).
- **ALC295**: DAC3 active causes noise or the wrong output (`alc295-disable-dac3`).
- **ALC298**: low speaker volume or no volume control (`alc298-spk-volume`).
- **Old Inspiron/Vostro**: subwoofer and jack (`mono-speakers`, `alc290-subwoofer`).
- **XPS13 (ALC288)**: `alc288-dell-xps13`.

## What this folder does

Tries, in order:

1. `options snd-hda-intel model=alc295-disable-dac3`
2. `model=dell-headset-multi`
3. `model=alc298-spk-volume`
4. `model=generic`
5. `options snd-intel-dspcfg dsp_driver=1`

Right away: unmutes the mixer (including `Auto-Mute Mode`), restarts PipeWire and selects the speaker output.

## Sources

- Model names: `Documentation/sound/hd-audio/models.rst` (`alc255-dell1`, `alc288-dell-xps13`, `alc298-dell1`, `alc298-spk-volume`, `alc295-disable-dac3`, `dell-headset-multi`)
- HD-Audio driver documentation: https://docs.kernel.org/sound/hd-audio/notes.html
