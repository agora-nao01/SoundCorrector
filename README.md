# SoundCorrector

Shell program that **tries to fix sound on Linux laptops**. It detects the brand from the DMI data, reads the sound card, codec, driver and sound server output, and applies the known fixes for that brand.

Fixes are **stored per brand folder** in `brands/`. The `brands/positivo/` folder has priority and is the most complete.

## Usage

```bash
./SoundCorrector diagnose            # reads the system and shows the problem
./SoundCorrector list                # lists the brands and folders
sudo ./SoundCorrector fix            # applies attempt 1 for the detected brand
./SoundCorrector test                # plays a test sound
./SoundCorrector gui                 # opens the graphical interface (GTK 3, Python)
sudo ./SoundCorrector install-boot    # installs the one-time boot screen service
sudo ./SoundCorrector boot-reboot    # reboots and shows the temporary boot screen once
sudo ./SoundCorrector next           # tries the next option if the last one gave no sound
sudo ./SoundCorrector revert         # undoes everything the program wrote
```

Options: `--simulate` (shows without changing), `--brand NAME` (forces the brand), `--quirk VALUE` (specific driver value), `--card N` (ALSA card).

## Temporary boot screen

The boot screen is a text console menu (Python + curses). It **does not appear on normal boots**. It appears one time only when you reboot with `./SoundCorrector boot-reboot` or with the **Reboot with boot screen** button in the graphical interface. The boot program deletes its one-time flag at start.

At boot you can: see the laptop, brand, current option and loaded quirk; test the sound (it sets the mixer first); toggle the speaker; cycle the volume (60/80/100%); choose a quirk value or apply the next attempt (writes the config and updates the initramfs); and reboot to load the option. Without a key press, the countdown continues the normal boot after 20 seconds. The menu continues boot after 180 seconds without keys.

`fix` writes one line to `/etc/modprobe.d/soundcorrector.conf`, keeps the original file in `/var/backups/soundcorrector/`, updates the initramfs and tries to adjust sound now (mixer, PipeWire and default output). **Reboot the computer so the driver option takes effect.** Test after boot. If it is still mute, run `next` and reboot again.

## Structure

```
SoundCorrector           main program (diagnose, apply, next, revert, test, gui)
SoundCorrector-gui       graphical interface (Python 3 + GTK 3, calls SoundCorrector)
SoundCorrector-boot      temporary boot options screen (Python 3 + curses, one time only)
lib/common.sh            shared functions (backup, modprobe, initramfs, PipeWire)
lib/diagnostics.sh       diagnostics and sound test
brands/positivo/         priority: ES8336/ES8326, C14/C15, C4128AP-15, Motion, LPE Audio
brands/samsung/          Galaxy Book (ALC298 + MAX98390/CS35L41)
brands/lenovo/           IdeaPad, ThinkPad, Legion (ALC257/ALC287 + CS35L41)
brands/hp/               Envy, Pavilion, Spectre, EliteBook (ALC245/ALC274/ALC295 + CS35L41)
brands/asus/             ExpertBook, ZenBook, ROG (ALC294/ALC3288 + CS35L41)
brands/acer/             Aspire, Nitro, Predator (ALC255/ALC245 + CS35L41)
brands/dell/             Inspiron, Vostro, XPS, Latitude (ALC255/ALC295/ALC298)
brands/generic/          brands without their own folder
ProcessRestore/          separate helper: saves open programs and restarts them after reboot
ProcessRestore/ProcessRestore-gui  graphical interface for ProcessRestore (GTK 3, Python); link in the SoundCorrector GUI footer
```

Each folder has a `fix.sh` (candidates and immediate adjustments) and a `README.md` (common problems, codecs, fixes and sources).

## Brands with the most sound error reports on Linux

There is no official statistic per brand. The order below comes from the number and repetition of public reports (forums, kernel bugzilla, Launchpad, GitHub) in 2025 and 2026:

| Rank | Brand | Chip/amplifier that fails most | Typical error |
|---|---|---|---|
| 1 | **Positivo** (Brazil) | Everest **ES8336/ES8326/ES8316 suite**; LPE Audio on Atom; Realtek ALC256/ALC269 | Card shows up, but the speaker stays "unavailable" or switches to `Dummy Output`; missing correct *quirk* for the speaker/headphone GPIO and the right SOF topology (GLK vs APL) |
| 2 | **Samsung** (Galaxy Book) | Realtek ALC298/ALC256 + **MAX98390** or CS35L41 | Internal speakers are mute; headphone, HDMI and Bluetooth work; amplifier is not initialized |
| 3 | **Lenovo** (IdeaPad/Legion) | Realtek ALC257/ALC287 + **CS35L41** | Speakers are mute or sound stops after a kernel update; missing DMI *quirk* for the board |
| 4 | **HP** (Envy/Pavilion/Spectre) | Realtek ALC245/ALC274/ALC295 + **CS35L41** | Speakers are mute and mute LEDs stay off; Auto-Mute cuts the sound; old kernel does not power the amplifier |
| 5 | **ASUS** (ExpertBook/ROG) | Realtek ALC294/ALC3288 + CS35L41 | Internal speakers are mute; weak internal microphone; quirk only lands in a new kernel |
| 6 | **Acer** (Aspire/Predator) | Realtek ALC255/ALC245 + CS35L41 | Headset jack has no microphone; subwoofer stuck at 100% on Predator |
| 7 | **Dell** (Inspiron/Vostro/XPS) | Realtek ALC255/ALC295/ALC298/ALC3204 | Headset jack not detected; subwoofer has no volume control |
| 8 | Others (Huawei MateBook with ES8336, CCE, Vaio, etc.) | ES8336/ES8326, Realtek | Dummy Output or mute speakers |

Main sources: Diolinux Plus (Positivo C14/C15/S14CT01/N1250), Linux Mint forum (Positivo Vision C14, Motion Q464C), Zorin forum (Vision C14 N100), vivaolinux (XC3550), kernel bugzilla 204727, 220808, 220950, Launchpad 2133791, 2156446, 2163143, the kernel `models.rst` documentation (valid `model=` names) and the community projects `Agrippa-Tech/Positivo-Motion-C4128g-ES8336-Audio-Fix`, `topzyray/galaxybook-linux-setup` and `Andycodeman/samsung-galaxy-book-linux-fixes`.

## Safety

- The program changes only `/etc/modprobe.d/soundcorrector.conf` and the state in `/var/lib/soundcorrector/`.
- Nothing changes with `--simulate`.
- `revert` restores the original file (or deletes the created file) and updates the initramfs.
- Nothing is done in firmware/BIOS. Updating the kernel and the SOF firmware package fixes many recent cases.
