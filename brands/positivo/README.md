# Positivo (priority folder)

Positivo laptops have the most reports of broken audio on Linux in Brazil. The most affected models use the **Everest ES8336/ES8326/ES8316** chip with **Sound Open Firmware (SOF)** on Intel Gemini Lake (Celeron/Pentium Silver N4xxx) and Alder Lake-N (N100) platforms. Older Atom laptops use **LPE Audio**.

## Models and known reports

| Model / board | Chip and driver | Symptom | Known fix |
|---|---|---|---|
| **C4128AP-15 / CG15DP2** (this laptop), C4128A-14/15 (Vision C14/C15), Motion C4128G | ACPI `ESSX8326`, card `sof-essx8336`, module `snd_soc_sof_es8336` (ES8336/ES8326) | Card is detected, but the speaker is "unavailable" and the default output is `auto_null` | *Quirk* `snd_soc_sof_es8336 quirk=0x40` (C14) or `0x01` (C15, Solus/kernel 7); test `0x02`, `0x10`, `0x1b0`; turn on the mixer switches; restart PipeWire |
| Vision C15 (ES8326) | `snd_soc_sof_es8336` with GLK topology, but the hardware uses SSP0 | No sound after an update | Replace the topology `sof-glk-es8336-ssp0.tplg` with `sof-apl-es8336-ssp0.tplg` (see below) |
| Vision C14 (N100) | ES8336, `snd_soc_sof_8336` | Dummy Output / mute | Test the *quirks* and install updated UCM2 (`alsa-ucm-conf`) |
| N1250 (government) | ES8336 | `Dummy sound` on many distros | ES8336 quirk or `options snd-hda-intel dmic_detect=0` |
| Motion Q464C / XC3550 (Atom x5-Z8300) | Realtek ALC5645 / codec reported as RT5640 in ACPI | HDMI and Bluetooth work; speakers and 3.5 mm jack are mute | BIOS: change LPE audio from ACPI to PCI; `options snd-intel-dspcfg dsp_driver=1`; `blacklist snd_hdmi_lpe_audio` |
| Motion / Atom | `snd_hdmi_lpe_audio` | Webcam and audio conflict | `blacklist snd_hdmi_lpe_audio` |
| Newer models with Realtek | `snd_hda_intel` (ALC256/ALC269) | No sound or headphone not detected | `model=generic`, `dmic_detect=0` or `dsp_driver=1` |

## What this folder does

`fix.sh` detects the active path (`es8336`, `lpe`, `hda` or `none`) and builds the list of attempts:

- **ES8336/ES8326**: `quirk=0x40`, `0x01`, `0x02`, `0x10`, `0x1b0`
- **LPE Audio**: `blacklist snd_hdmi_lpe_audio`, `dsp_driver=1`
- **HDA Realtek**: `model=generic`, `dmic_detect=0`, `dsp_driver=1`

Then it adjusts sound right away:

1. `Speaker Switch` and `Headphone Switch` on; DAC and headphone volume at 100%.
2. Simple controls from older recipes (`Speaker on`, `Headphone on`, `DAC 191`, PGA 32), when they exist.
3. Restarts PipeWire/WirePlumber.
4. Selects the `HiFi` profile and the speaker output, unmutes it and sets it to 80%.

## How to use

```bash
./SoundCorrector diagnose
sudo ./SoundCorrector fix          # attempt 1: quirk=0x40 (ES8336)
# reboot and test:
./SoundCorrector test
sudo ./SoundCorrector next         # attempt 2: quirk=0x01 (and so on)
# force a specific value:
sudo ./SoundCorrector fix --quirk 0x10
# undo:
sudo ./SoundCorrector revert
```

The meaning of the bits changes between kernel versions. On Ubuntu/Mint kernels 6.8+: `0x01`/`0x02` = codec SSP, `0x10` = speaker on GPIO1, `0x40`/`0x80` = GPIO polarity for headphone/speaker. That is why the program **tests one option at a time**.

## Manual fixes that do not change the driver

**GLK -> APL topology** (reported on the Positivo C15, new kernel + SOF package):

```bash
sudo cp /lib/firmware/intel/sof-tplg/sof-glk-es8336-ssp0.tplg /lib/firmware/intel/sof-tplg/sof-glk-es8336-ssp0.tplg.original
sudo cp /lib/firmware/intel/sof-tplg/sof-apl-es8336-ssp0.tplg /lib/firmware/intel/sof-tplg/sof-glk-es8336-ssp0.tplg
```

**C14-specific UCM2** (when the speaker profile does not show up): back up and replace `/usr/share/alsa/ucm2/Intel/sof-essx8336/HiFi.conf` with the file that has `Speaker Switch on` and `Differential Mux lin1-rin1` from the Diolinux recipe (see sources). The mixer adjustment in `SoundCorrector` already tries to turn on those controls.

**Update the system**: a recent kernel (7.x on Mint/Ubuntu HWE) and the SOF firmware package (`firmware-sof-signed` or equivalent) fix part of the newer models.

**See the *quirk* that the kernel applied**:

```bash
sudo dmesg | grep -iE "sof-essx8336|quirk|es83"
```

## Sources

- Diolinux Plus: "Corrigindo Problemas de Áudio - Positivo Cxx" (C14, `quirk=0x40`, UCM2) — https://plus.diolinux.com.br/t/corrigindo-problemas-de-audio-positivo-cxx/72333
- Diolinux Plus: "Atualização da compatibilidade do som do positivo C15 com o Linux" (quirk `0x01`, GLK->APL topology) — https://plus.diolinux.com.br/t/atualizacao-da-compatibilidade-do-som-do-positivo-c15-com-o-linux/82551
- Diolinux Plus: "Notebook Positivo N1250 Dummy sound" — https://plus.diolinux.com.br/t/notebook-positivo-n1250-dummy-sound-com-distros-linux/62540
- Diolinux Plus: "Instalando Linux na linha Motion da Positivo" (`blacklist snd_hdmi_lpe_audio`) — https://plus.diolinux.com.br/t/instalando-linux-na-linha-motion-da-positivo/65081
- Linux Mint forum: "Positivo Vision C14 não tem som no Mint 22" — https://forums.linuxmint.com/viewtopic.php?t=431473
- Linux Mint forum: "Positivo Motion Q464C-O sem som" and "Positivo XC3550" — https://forums.linuxmint.com/viewtopic.php?t=392296
- Zorin forum: "No Sound on Positivo Vision C14 (N100 / ES8336)" — https://forum.zorin.com/t/help-no-sound-on-positivo-vision-c14-intel-n100-es8336-zorin-os-18/57037
- GitHub: Agrippa-Tech/Positivo-Motion-C4128g-ES8336-Audio-Fix — https://github.com/Agrippa-Tech/Positivo-Motion-C4128g-ES8336-Audio-Fix
- Kernel: `sound/soc/intel/boards/sof_es8336.c` and `Documentation/sound/hd-audio/models.rst`
