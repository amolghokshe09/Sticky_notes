# Sticky Notes for the Omarchy panel

Left click opens **only the saved-notes manager**. Click again to raise the same manager, not the individual notes. Right click creates a blank note. Closing an individual note window hides it without deleting its contents.

## Manual install

1. Install Linux Mint **Sticky** from your distribution (Arch: `sudo pacman -S sticky`). This integration uses the system GTK 3/Python/XApp modules, schemas and resources; it is not a standalone app. Tested with Arch `sticky 1.33-1`, `/usr/bin/python3`, `/usr/lib/sticky`, `/usr/share/sticky`, and X11/XWayland. A different upstream layout or version needs a port/retest.
2. From this package directory, run `sh test.sh` first (requires `xvfb-run`, Xvfb, xauth and dbus-run-session). It uses a disposable home, private display and private bus, not your notes or panel.
3. Install the patched entry point under your own account. The guard refuses to replace an existing file or symlink:

   ```sh
   dest="$HOME/.local/bin/sticky-panel"
   [ ! -e "$dest" ] && [ ! -L "$dest" ] && install -Dm755 sticky.py "$dest"
   ```

4. Back up your panel configuration. In `${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/shell.json`, merge the **single object** from `panel-entry.json` into `bar.layout.centerBegin` (for example, just after the recording indicator). Replace an existing `local.sticky` entry rather than duplicating it. Do not replace the entire layout. The GUI session must find `sticky-panel` on `PATH`; otherwise use the installed executable’s resolved absolute path on **that machine** in both commands. Do not assume JSON expands `~` or `$HOME`. Use `Notes` for `text` if the icon font is missing. Reload the bar using the reload method for your Omarchy version.
5. Stock and patched Sticky share `org.x.sticky` and the normal notes store. If stock Sticky is already running, save your work and quit it normally before the first panel launch. If it owns the name again after login, check its autostart preference. Do not run both variants or substitute `--toggle`/`ShowNotes` for `--manager`.

### Optional: reveal on bar hover

Leave the entry as provided for an always-visible button. On a compatible Omarchy Quickshell bar, add `"hoverOnly": true` to the Sticky entry. If not already installed, copy `hover-controls.qml` into the `omarchy/bar/modules/` directory beside `shell.json` (i.e. `omarchy/bar/modules/hover-controls.qml` relative to your config root), and add `{"id":"hover-controls","type":"qml"}` once in the same layout array. Reuse an existing controller; do not overwrite another module. This local controller hides **every** slot marked `hoverOnly` until the pointer enters the bar; the flag alone is not a standard Quickshell feature. If your shell differs, omit the controller and flag. No service needs to be stopped for hover.

## Manual uninstall

Remove only `local.sticky` (or restore the previous entry), then reload the bar. Remove the optional QML entry and file only if you added them and no other buttons depend on them. Quit the patched app normally and remove the executable you installed: `rm -i -- "$HOME/.local/bin/sticky-panel"`. Launch stock Sticky normally if desired and restore any autostart preference you changed. **Leave the Sticky configuration, notes and backups untouched.**

## Attribution

`sticky.py` is a modified entry point from [Linux Mint Sticky 1.33](https://github.com/linuxmint/sticky/tree/1.33), copyright 2022 Linux Mint. Local changes select X11, avoid mapping the dummy parent, hide compositor-closed note windows, and add manager-only activation and visibility handling. Upstream helpers and artwork are supplied by the installed system package. On updates, compare against the new upstream entry point and rerun the isolated test.

Upstream `COPYING` contains GPLv2; `upstream-copyright` reproduces the upstream notice verbatim (it labels the license GPL-2 but its prose says version 3 or later). Arch declares GPL-2.0-or-later. Both GPL texts are included; the upstream notices have not been rewritten. `hover-controls.qml` is a local panel integration, not part of Mint Sticky.
