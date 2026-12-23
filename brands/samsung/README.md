# Samsung (Galaxy Book)

Second brand with the most reports of broken sound on Linux. The typical problem on the **Galaxy Book 3/4/5** is the internal speaker amplifier (MAX98390 or Cirrus CS35L41), which the Linux driver does not initialize. The 3.5 mm headphone, HDMI and Bluetooth work.

## Common problems

- **ALC298 + 4x MAX98390** (Book4/Book5 Pro): internal speakers are mute, `speaker_outs=0` in dmesg.
- **ALC298/ALC256**: headphone and HDMI work; internal speaker is mute; needs the amplifier *quirk* (`alc298-samsung-amp`).
- **ALC256**: headphone jack problem (`alc256-samsung-headphone`).

## What this folder does

Tries, in order:

1. `options snd-hda-intel model=alc298-samsung-amp`
2. `model=alc298-samsung-headphone`
3. `model=alc256-samsung-headphone`
4. `options snd-intel-dspcfg dsp_driver=1` (older driver)

Right away, it turns off the driver `power_save`, unmutes the mixer, restarts PipeWire and selects the speaker output.

## Limits

On many Galaxy Book laptops the real fix comes from a **new kernel (6.10+/6.17+)** or from a community project with DKMS that applies HDA verbs to the amplifier:

- https://github.com/topzyray/galaxybook-linux-setup
- https://github.com/Andycodeman/samsung-galaxy-book-linux-fixes

## Sources

- Kernel bugzilla 220808 (Galaxy Book4 Pro 360 — ALC298 + MAX98390) — https://bugzilla.kernel.org/show_bug.cgi?id=220808
- Kernel bugzilla 220950 (Book4 Pro — ALC298, DKMS solution) — https://bugzilla.kernel.org/show_bug.cgi?id=220950
- Ubuntu Discourse: Galaxy Book 5 Pro 360 no sound — https://discourse.ubuntu.com/t/samsung-galaxy-book-5-pro-360-np960qha-kg2de-no-audio-from-speakers/75747
- Model names: `Documentation/sound/hd-audio/models.rst` (`alc298-samsung-headphone`, `alc256-samsung-headphone`)
