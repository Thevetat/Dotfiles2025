#!/usr/bin/env bash
set -euo pipefail

if ! command -v node >/dev/null 2>&1; then
  echo "Node.js is required to update Pi's keybindings safely." >&2
  exit 1
fi

config_dir="${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}"
keybindings_file="$config_dir/keybindings.json"
mkdir -p "$config_dir"

node - "$keybindings_file" <<'NODE'
const fs = require("node:fs");
const path = require("node:path");

const file = process.argv[2];
let config = {};

if (fs.existsSync(file)) {
  config = JSON.parse(fs.readFileSync(file, "utf8"));
}

config["app.clipboard.pasteImage"] = ["ctrl+v", "alt+v"];

const temporary = `${file}.tmp`;
fs.writeFileSync(temporary, `${JSON.stringify(config, null, 2)}\n`, "utf8");
fs.renameSync(temporary, file);
console.log(`Configured Pi clipboard keys: ${file}`);
NODE

cat <<'EOF'
Pi is ready for Windows clipboard images in WSL.
Fully close and reopen Windows Terminal after running windows/windows-terminal/setup.ps1.
With komorebi AutoHotkey active, Ctrl+V pastes text or screenshots in local Pi.
Ctrl+Shift+V pastes text; Ctrl+Alt+V sends literal Ctrl+V without the screenshot bridge.
EOF
