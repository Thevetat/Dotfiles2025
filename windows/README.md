# Windows

Windows-specific configuration is rooted here rather than mixed into the
portable Unix-style dotfiles tree.

## Setup

Run from PowerShell:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\windows\setup.ps1
```

The setup script installs required packages, configures the `Win` key as the
Super modifier, starts komorebi with AutoHotkey, creates Startup shortcuts,
and applies the Windows Terminal appearance and input mappings.

For Pi running inside WSL, also run this from Ubuntu after the dotfiles checkout:

```bash
~/windows/pi-wsl/setup.sh
```

## Clipboard in Windows Terminal

- **Ctrl+V** pastes text as usual. After **Win+Shift+S**, the komorebi AutoHotkey
  script offers the image to Ubuntu and sends **Ctrl+Alt+V** to the focused
  Windows Terminal window. Use this in local Pi or AGY inside Herdr. In other
  terminal apps this sends literal Ctrl+V. Text and copied files take priority.
- **Ctrl+Shift+V** always uses Windows Terminal's text paste, including over SSH.
- Drag to copy in Herdr. Fullscreen Pi handles its own selections; the WSL Herdr
  shell sets `PI_CLIPBOARD_OSC52=1` to send them to the foreground terminal too.
  If the clipboard doesn't change, **Shift+drag** over
  visible text to select in Windows Terminal instead. Copy on select is enabled.
  Zoom the pane first if the selection would cross splits.
- **Ctrl+Alt+V** sends literal Ctrl+V without the image handoff, e.g. for
  Neovim block selection. Neither shortcut forwards an image over ordinary SSH.
- When connecting from a Mac, use **Cmd+V** in the Mac terminal for text.
  Windows Terminal's bindings don't apply to that connection.

A long-lived Herdr server can inherit a Windows service clipboard instead of the
interactive desktop's. The hotkey starts `~/.local/libexec/herdr-paste.py` via
`wsl.exe` on that desktop. It offers one PNG in memory for up to five seconds via
`/run/user/$UID/herdr-snip.sock`. The next matching `~/.local/bin/wl-paste` image
read in the same user's WSL Herdr environment consumes it. This is per user, not
per pane. No shared clipboard is overwritten. The helper requires Ubuntu's Python 3,
`wl-clipboard`, the WSL dotfiles checkout on PATH before `/usr/bin`, and an active
user runtime directory. Reload the desktop script with **Alt+O** after changes.
Pi binds `ctrl+v` and `alt+v`; physical Alt+V belongs to komorebi.

## Layout

- `komorebi/komorebi.ahk`: Super-key bindings backed by komorebi
- `windows-terminal/setup.ps1`: Ubuntu default, Tokyo Night Storm, and clipboard shortcuts
- `pi-wsl/setup.sh`: merge Pi clipboard keybindings inside WSL
- `setup.ps1`: idempotent Windows bootstrap

The existing live komorebi engine configuration remains in
`~/.config/komorebi`. `KOMOREBI_CONFIG_HOME` points there while AutoHotkey runs
directly from this directory.

## Important Bindings

- `Win+H/J/K/L`: focus tiled windows
- `Win+Shift+H/J/K/L`: move tiled windows
- `Win+1-8`: focus a workspace
- `Win+Shift+1-8`: move a window to a workspace
- `Win+Enter`: Ubuntu with Herdr's named `main` session (reattaches on each press)
- `Win+Ctrl+Enter`: plain Ubuntu
- `Win+S`: Windows Terminal quake window
- `Win+Shift+O`: focus or launch Obsidian
- `Ctrl+Shift+E` or `Win+Ctrl+E`: snapshot state, restart Komorebi cleanly, and retile
- `Win+Space`: Raycast, intentionally not intercepted by AutoHotkey

`DisableLockWorkstation=1` frees `Win+L` for focus-right. This disables all
Windows workstation locking for the current user and may require one sign-out
or restart after first setup.
