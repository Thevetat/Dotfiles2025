# Herdr alongside tmux

Herdr runs natively on macOS and Aether and inside WSL on Windows.
Tmux, its live sessions, and the `tm`/`tdl` helpers remain available.

## Launch

- From a plain terminal, `hd` creates or attaches to this machine's `default`
  session. In interactive zsh, `herdr` uses the same SSH-safe launcher.
- Detach with **Ctrl+Space, d** or close the terminal. Run `hd` to return to
  `default` with your panes still running.
- `hd --session main` returns to the separate `main` session. `Super+Enter`
  on Hyprland and `Win+Enter` on Windows explicitly select `main`.
- `Win+Ctrl+Enter` opens a plain Ubuntu terminal.
- `hd --session other-name` creates or attaches to another named session.
- `hd --remote aether` opens Aether's `default` session, not the local one.
- After a Linux Herdr upgrade, a live server may pass `HERDR_BIN_PATH` ending
  in ` (deleted)` to new panes. `~/.zshenv` repairs that CLI path without
  changing the session or socket. In older shells, source `~/.zshenv` before
  relaunching Pi so the subagent launcher inherits the corrected path.
- Do not launch inside tmux for normal use: both use Ctrl+Space. If temporarily
  nested, press Ctrl+Space twice to send the prefix through the outer tmux.

One server owns each machine's processes. Machine switching does not mix local
and remote panes in a single tab. Use separate client windows to see both at
once. Multiple clients may view different tabs independently; on the same tab,
the last interacting client controls its terminal size.

## Keys

`P` means press **Ctrl+Space**, release, then press the following key.
Uppercase letters mean Shift. Help (`P ?`) shows the complete active keymap.

| Key | Action |
| --- | --- |
| `P n` | New tab (tmux window) |
| `P s` or `P -` | Side-by-side split |
| `P v` or `P \|` | Stacked split |
| `Ctrl+h/j/k/l` | Navigate Neovim splits and Herdr panes seamlessly |
| `P arrows` | Focus panes without editor awareness |
| `P h/j/k/l` | Swap panes |
| `P H/J/K/L` | Resize panes (Herdr's ratio-based increments) |
| `P z` | Zoom/unzoom |
| `P w` or `P x` | Close pane |
| `P W` | Close tab |
| `P r` | Rename tab |
| `P 1–9` | Select tab |
| `P Tab` / `P Shift+Tab` | Next / previous tab |
| `P o` | Next pane |
| `P ;` | Last pane (Herdr may cross tabs/workspaces) |
| `P P` | Move live pane to a new tab |
| `P e` | Balance the existing arrangement without moving panes |
| `P E` | Equal-height rows — preserves your tmux binding |
| `P t` | Tiled grid — preserves your tmux binding |
| `P =` | Same non-rearranging balance action as `P e` |
| `P c` or `P [` | Copy mode |
| `P Alt+e` | Open scrollback in `$EDITOR` |
| `P Ctrl+l` | Send Ctrl+L to the application (does not erase scrollback) |
| `P p` | Searchable session/workspace/tab navigator |
| `P g` | Workspace navigation mode |
| `P N` | New workspace |
| `P Alt+w` | Rename workspace |
| `P Alt+x` | Close workspace (confirmation enabled) |
| `P Alt+1–9` | Select workspace |
| `P b` | Toggle sidebar |
| `P ,` | Settings |
| `P R` | Reload config |
| `P d` | Detach, leave processes running |

**Layout caveat:** unzoom with `P z` before `E/t`. Wrangler rearranges live
panes through a temporary tab, so a reshape can visibly shuffle. It never uses
`layout.apply` to recreate processes. If recovery fails, its error names the
staging tab containing the surviving panes. `P e` and `P =` change only ratios
and do not require a staging tab. Normal equalization is manual; the Pi
subagent extension also invokes it automatically after its own pane splits and
closes.

**Copy-mode differences:** `v` selects, `y` copies, `/` and `?` search, and
`n/N` repeat. Tmux's custom `f/F` search bindings are not carried over. Keyboard
navigation inside Neovim uses normal mode, matching the upstream bridge.
`Ctrl+h/j/k/l` intentionally take precedence over shell readline shortcuts.

## Clipboard, appearance, and persistence

- Tab bar stays on top; palette follows the terminal; no outer pane frames,
  pane gaps, or scrollbar columns.
- In WSL Herdr, the `wl-copy`, `xclip`, `xsel` and `pbcopy` wrappers mirror
  ordinary UTF-8 clipboard writes to the foreground terminal via OSC 52.
  `~/.local/libexec/herdr-copy.py` uses Python 3 and the native clipboard
  tools. Reads, explicit image transfers, primary selections, detached jobs
  and payloads above 75,000 bytes stay local. Use `/usr/bin/wl-copy` for
  local-only data. With multiple clients, interact in the intended client
  before copying; OSC 52 does not identify the desk that initiated a command.
- Neovim mirrors `+` yanks via its own UI; `p` still reads WSLg. Restart the
  editor to pick up the provider. Fullscreen apps such as AGY can handle their
  own mouse drags; the wrappers only apply if an app calls those tools.
- Fullscreen Pi handles its own drags. In WSL Herdr, zsh sets
  `PI_CLIPBOARD_OSC52=1` so Pi also sends copied text to the foreground terminal
  instead of relying on WSLg to sync it. This is additive: Pi still writes to
  the WSL clipboard. Launch Pi from a new shell after changing this setting.
- Herdr mouse selections and copy-mode yanks on WSL ask the outer terminal to copy
  via OSC 52. The toast isn't an acknowledgement from the desktop. For visible
  text in Windows Terminal, Shift+drag bypasses Herdr and copies on release.
- Paste text with `Ctrl+V` or `Ctrl+Shift+V` in Windows Terminal, or `Cmd+V`
  from a Mac over SSH. Each uses the clipboard at the keyboard, not the pane's.
- After `Win+Shift+S`, press `Ctrl+V` for screenshots in local Pi or AGY. The
  komorebi AutoHotkey script offers the PNG to WSL for one read and then sends
  `Ctrl+Alt+V` to Windows Terminal. See `~/windows/README.md` for the handoff.
  Herdr's remote image shortcut `Alt+V` is separate;
  the Windows komorebi hotkeys intercept it when active.
- In-app notifications show background-agent activity. The agent list labels
  machines, colors Local green / Aether blue, and sorts by priority.
- Scrollback cap: **64 MiB per pane**, not a line count or total memory ceiling.
- Saved pane screen history is **off**: terminal contents are not explicitly
  persisted by Herdr's experimental history feature. Session metadata still
  persists, and applications keep their own logs/history.
- Detach preserves live processes. A server stop, WSL shutdown, or host reboot
  does not. Layout restore is not arbitrary process restore. Native agent
  conversation resume additionally requires that agent's official integration;
  installing navigation/layout plugins does not install agent integrations.

## Installation and plugins

Run `~/.local/bin/setup-herdr` from a normal zsh on each host. It installs the
reviewed stable 0.9.0 binary only if Herdr is missing, with release SHA-256
verification. It leaves existing binaries and running sessions alone.

The setup script pins these upstream plugins to reviewed commit hashes:

- [vim-herdr-navigation](https://github.com/paulbkim-dev/vim-herdr-navigation)
  (`79679da`): editor-aware navigation; Bash + jq.
- [herdr-equalize-splits](https://github.com/markhuot/herdr-equalize-splits)
  (`80aabe0`): same-layout balance; Node standard library.
- [herdr-wrangler](https://github.com/jone/herdr-wrangler)
  (`5dc8e77`): columns/rows/grid; Python standard library.

They have no install-time builds, startup hooks, or automatic layout hooks.
`setup-herdr` links the installed navigator's `editor/nvim.lua` into
`~/.local/share/herdr/editor/navigation.lua`; Neovim loads it only inside Herdr.
No second Lazy-managed checkout or lockfile change is needed. Tmux's Neovim
plugin and mappings remain active outside Herdr.

Plugins must exist on **both servers**. Remote actions run on the selected host,
not on the client. Both hosts use the same config. Noninteractive zsh exposes
the installed default Node version (including numeric aliases such as `22`) so
a server started over SSH can run the Node plugin without an interactive shell.

## Saved SSH machines

On the WSL client:

```sh
hd machine add aether --label Aether
hd machine list
```

Add only once; use the profile ID from `machine list` for rename/disable/remove.
Profiles and SSH credentials are not synced through public dotfiles. Setup uses
existing SSH authentication and requires approval if installation, authentication,
or replacement of an incompatible server is needed. Never approve a server
replacement without accounting for its running processes.

`hd` prepends a private-to-the-process SSH wrapper directory to PATH. Herdr's
SSH transport gets `ClearAllForwardings=yes`, avoiding collisions with your
existing development-port tunnels. The wrapper delegates ordinary SSH commands
inside Herdr panes (`HERDR_ENV=1`) unchanged. It does not edit `~/.ssh`, change
Tailscale, or create/replace dev tunnels. Aether's local interactive SSH hook
attaches to `default` and skips automatic attachment inside Herdr panes.

## Updates and rollback

- Direct binary updates: `hd update`. Compatible running servers stay alive;
  defer server restarts until their processes can stop. Do not enable
  experimental `--handoff` automatically.
- Plugins do not silently track HEAD. Review new revisions, update the pins in
  `setup-herdr`, and rerun it on both hosts. Neovim's bridge follows the installed
  plugin through the generated link.
- Return to tmux with `tm` from a plain terminal (`Win+Ctrl+Enter`). Existing
  tmux sessions are untouched; `Super+Enter` is now the Herdr launcher.
- Detaching Herdr does not stop its agents. Use `hd session stop main` only when
  you mean to terminate that session's processes. Explicit CLI commands keep
  normal Herdr targeting (inherited session inside a pane, default outside);
  use `hd --session main <command>` when targeting main from an outside shell.
  Remote profile removal disconnects the client without killing remote processes.
