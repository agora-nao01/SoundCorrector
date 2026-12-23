# HP (Envy, Pavilion, Spectre, EliteBook)

HP is fourth on the list, above all **Envy x360**, **Pavilion** and **Spectre** with Realtek ALC245/ALC274/ALC295 and **Cirrus CS35L41** amplifiers.

## Common problems

- **Envy x360 (ALC245 + CS35L41)**: internal speakers are mute; mute LEDs stay off; an old kernel (6.8) does not turn on the amplifier output stage.
- **Pavilion AIO (ALC274)**: speakers are mute; needs COEF verbs in the codec and `power_save=0`.
- **Realtek Auto-Mute**: cuts the speakers when it detects a "ghost" headphone.
- **Mute LED**: `hp-gpio-led`, `hp-gpio4`.

## What this folder does

Tries, in order:

1. `options snd-hda-intel power_save=0`
2. `model=hp-gpio-led`
3. `model=hp-gpio4`
4. `model=alc295-hp-x360`
5. `options snd-intel-dspcfg dsp_driver=1`

Right away: sets `power_save` to 0, unmutes the mixer, turns off `Auto-Mute Mode`, restarts PipeWire and selects the speaker output.

## Tip

On Envy laptops with CS35L41, the real fix is usually **kernel 6.17 or newer**. Update it and repeat the test.

## Sources

- Ken LaCroix: "Fix: No Sound from Speakers on Linux (HP Envy x360, CS35L41 + ALC245)" — https://www.kennethlacroix.me/blog/cs35l41-no-sound-linux-hp-envy
- Kernel bugzilla 216311: HP Envy x360 15, ALC245 + CS35L41 — https://bugzilla.kernel.org/show_bug.cgi?id=216311
- Nodak Engineering: HP Pavilion AIO 27, ALC274 — https://nodakengineering.com/?p=1480
- Model names: `Documentation/sound/hd-audio/models.rst` (`hp-gpio-led`, `hp-gpio4`, `alc295-hp-x360`)
