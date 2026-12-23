# ProcessRestore

Small, separate program that **saves the programs running in your user session and starts them again after a reboot** (at login).

It does not touch the sound fixer (`SoundCorrector`) and needs no root access.

## Usage

```bash
./ProcessRestore save        # saves the programs that are open now
./ProcessRestore list        # shows the saved list
./ProcessRestore restore     # starts the saved programs now (for a test)
./ProcessRestore enable      # turns on autostart: restore them at every login
./ProcessRestore disable     # turns off autostart
./ProcessRestore clear       # deletes the saved list
./ProcessRestore gui         # opens the graphical interface (GTK 3, Python)
./ProcessRestore help
```

Option: `--simulate` (or `-n`) shows what would be done without changing anything.

Typical use: open the programs you use, run `./ProcessRestore save`, then `./ProcessRestore enable`. On the next boot, the programs start again at login. Run `save` again when you want to change the list.

## Graphical interface

`./ProcessRestore gui` opens a GTK 3 window with three pages: **Overview** (status and Save/Restore buttons), **Saved list** (programs saved, with Save/Restore/Clear) and **Autostart** (Enable/Disable). The window calls `./ProcessRestore` for every action, so it needs no root password. You can also open it from the **ProcessRestore** link in the SoundCorrector GUI footer.

## How it works

- `save` reads `/proc`, keeps only programs of your user that are not part of the desktop session (systemd, PipeWire, GNOME/KDE/XFCE panels, portals, background helpers, browser renderer processes, etc.) and writes the list to `~/.config/process-restore/saved.tsv`.
- Each entry stores the executable, the working folder and the command line.
- `restore` starts each saved program in the background, from its old working folder, and skips programs that are already running or no longer installed.
- `enable` writes `~/.config/autostart/process-restore.desktop`, a standard XDG autostart entry. GNOME, KDE, XFCE and other desktop environments start it at login.

## Notes

- Flatpak apps are saved as `flatpak run <app-id>` and Snap apps as `snap run <name>`, so they start the right way.
- Only programs from your user session are saved. System services are not touched.
- The program does not restore window positions or unsaved data; it only starts the programs again.
- The script is in English and has no external dependencies.
