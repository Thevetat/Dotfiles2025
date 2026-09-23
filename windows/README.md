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

Fully close and reopen Windows Terminal after either terminal-input setup changes.

## Pi image paste in WSL

Windows Terminal normally consumes `Ctrl+V` itself. That can paste terminal text,
but it cannot transfer a clipboard image to Pi. Pi's Windows/WSL fallback is
`Alt+V`, which is not reliable in every Windows Terminal input path.

The reproducible fix has two parts:

1. `windows/windows-terminal/setup.ps1` forwards `Ctrl+V` to the terminal
   application and moves Windows Terminal's ordinary paste action to
   `Ctrl+Shift+V`.
2. `windows/pi-wsl/setup.sh` merges this Pi keybinding into
   `~/.pi/agent/keybindings.json`:

   ```json
   {
     "app.clipboard.pasteImage": ["ctrl+v", "alt+v"]
   }
   ```

After setup, use `Win+Shift+S` and then `Ctrl+V` in Pi. This configuration does
not patch Pi's installed package and therefore survives Pi updates. The Pi
keybinding is harmless on native Linux; the Windows Terminal mapping applies
only to Windows Terminal.

## Layout

- `komorebi/komorebi.ahk`: Super-key bindings backed by komorebi
- `windows-terminal/setup.ps1`: Ubuntu default, Tokyo Night Storm, and Pi-compatible `Ctrl+V`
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
- `Win+Space`: Raycast, intentionally not intercepted by AutoHotkey

`DisableLockWorkstation=1` frees `Win+L` for focus-right. This disables all
Windows workstation locking for the current user and may require one sign-out
or restart after first setup.
