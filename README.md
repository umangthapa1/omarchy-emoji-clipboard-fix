# Omarchy Emoji Clipboard Fix

A community fix for the Omarchy Quattro emoji picker clipboard issue.

## Problem

In affected versions of Omarchy Quattro, selecting an emoji using:

`Super + Ctrl + E`

inserts the emoji into the focused application, but the emoji is not retained in the clipboard.

For example:

1. Press `Super + Ctrl + E`
2. Select an emoji
3. The emoji is inserted
4. The picker closes
5. Pressing `Ctrl + V` does nothing

## Root Cause

Omarchy's `omarchy-menu-emoji-insert` script uses `wl-copy` like this:

```bash
printf '%s' "$emoji" | wl-copy --type text/plain --sensitive --foreground &
copy_pid=$!
````

The script then kills the `wl-copy` process:

```bash
sleep 0.15
wtype -M shift -k Insert -m shift 2>/dev/null || true
sleep 0.2

kill "$copy_pid" 2>/dev/null || true
```

`wl-copy` is responsible for providing the clipboard contents to Wayland applications.

When the process is killed, it disconnects from the Wayland compositor and the clipboard contents are cleared.

## Fix

The fixed script removes `--sensitive`, `--foreground`, backgrounding, PID tracking, and the `kill` command.

The new implementation is:

```bash
printf '%s' "$emoji" | wl-copy --type text/plain

sleep 0.15
wtype -M shift -k Insert -m shift 2>/dev/null || true
```

`wl-copy` is allowed to fork normally and continue serving clipboard requests in the background.

## Requirements

* Omarchy Quattro
* Wayland
* `wl-clipboard`
* `wtype`

On Arch/Omarchy:

```bash
sudo pacman -S wl-clipboard wtype
```

## Installation

Clone the repository:

```bash
git clone https://github.com/umangthapa1/omarchy-emoji-clipboard-fix.git
cd omarchy-emoji-clipboard-fix
```

Make the scripts executable:

```bash
chmod +x install.sh uninstall.sh bin/omarchy-menu-emoji-insert
```

Run the installer:

```bash
./install.sh
```

### Quick Install

```bash
git clone https://github.com/umangthapa1/omarchy-emoji-clipboard-fix.git && cd omarchy-emoji-clipboard-fix && chmod +x install.sh uninstall.sh bin/omarchy-menu-emoji-insert && ./install.sh
```

The installer automatically backs up the original script before replacing it:

```text
/usr/bin/omarchy-menu-emoji-insert.omarchy-backup
```

## Usage

After installation:

1. Press `Super + Ctrl + E`
2. Select an emoji
3. The emoji is inserted into the focused application
4. Press `Ctrl + V`
5. The emoji should still be available in the clipboard

## Testing

You can test the clipboard independently:

```bash
printf '%s' "😀" | wl-copy --type text/plain
sleep 0.5
wl-paste
```

Expected output:

```text
😀
```

The clipboard should still work after waiting:

```bash
sleep 2
wl-paste
```

Expected output:

```text
😀
```

## Uninstall

To restore the original Omarchy script:

```bash
./uninstall.sh
```

The installer creates a backup at:

```text
/usr/bin/omarchy-menu-emoji-insert.omarchy-backup
```

The uninstall script restores this backup.

## Manual Installation

Replace:

```text
/usr/bin/omarchy-menu-emoji-insert
```

with:

```bash
#!/bin/bash

# omarchy:summary=Insert an emoji into the focused application
# omarchy:group=menu
# omarchy:args=<emoji>
# omarchy:hidden=true

emoji="${1:-}"

[[ -n "$emoji" ]] || exit

printf '%s' "$emoji" | wl-copy --type text/plain

sleep 0.15
wtype -M shift -k Insert -m shift 2>/dev/null || true
```

Then run:

```bash
sudo chmod +x /usr/bin/omarchy-menu-emoji-insert
```

## Why This Works

`wl-copy` normally forks into the background and continues serving clipboard requests.

The original script uses:

```bash
--foreground
```

which prevents `wl-copy` from forking.

It then manually kills the process:

```bash
kill "$copy_pid"
```

This disconnects `wl-copy` from the Wayland compositor and causes the clipboard contents to disappear.

The fixed version allows `wl-copy` to manage its own lifetime, keeping the emoji available for subsequent paste operations.

## Notes

This is a community-maintained workaround and is not an official Omarchy package.

An Omarchy update may overwrite:

```text
/usr/bin/omarchy-menu-emoji-insert
```

If the issue is fixed upstream, this workaround may no longer be necessary.

## License