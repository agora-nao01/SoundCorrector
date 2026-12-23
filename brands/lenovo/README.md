# Lenovo (IdeaPad, ThinkPad, Legion)

Lenovo is third on the list: recent **IdeaPad** and **Legion** laptops use Realtek ALC257/ALC287 with **Cirrus CS35L41** amplifiers and depend on board *quirks* that arrive with each kernel version.

## Common problems

- **IdeaPad (ALC257, e.g. Slim 3 15ARP10)**: internal speakers are mute; the driver falls back to the generic ALC257 *fixup*.
- **Legion 7 (ALC287 + 2x CS35L41)**: internal sound stops after a kernel update (regression in a quirk entry).
- **CS35L41**: the amplifier sleeps and does not come back; `power_save=0` eases or fixes it.
- **Subwoofer on an old IdeaPad**: `model=ideapad`.

## What this folder does

Tries, in order:

1. `options snd-hda-intel power_save=0`
2. `model=lenovo-spk-noise`
3. `model=alc294-lenovo-mic`
4. `model=generic`
5. `options snd-intel-dspcfg dsp_driver=1`

Right away, it sets `power_save` to 0, unmutes the mixer, restarts PipeWire and selects the speaker output.

## Tip

If attempt 1 does not fix it, update the kernel (6.17+ has the *quirks* for newer boards) and run `SoundCorrector next`.

## Sources

- CachyOS forum: IdeaPad Slim 3 15ARP10, ALC257 no sound — https://discuss.cachyos.org/t/the-lack-of-audio-playback-through-the-internal-realtek-speakers-in-dual-boot-set-up/32472
- Launchpad 2163143: Legion 7 16ITHg6, ALC287 + CS35L41, regression — https://bugs.launchpad.net/ubuntu/+source/linux/+bug/2163143
- Model names: `Documentation/sound/hd-audio/models.rst` (`lenovo-spk-noise`, `alc294-lenovo-mic`, `ideapad`, `thinkpad`)
