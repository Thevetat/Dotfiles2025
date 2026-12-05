#!/bin/bash
set -euo pipefail

export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_INSTALL_CLEANUP=1
export PATH="/opt/homebrew/bin:$PATH"
configuration="$HOME/.config/yabai"
tap="$(brew --repository)/Library/Taps/thevetat/homebrew-mac-restore"
formula="$tap/Formula/yabai-macos27.rb"

mkdir -p "$tap/Formula"
if [[ ! -e "$formula" ]]; then
    ln -s "$configuration/formulae/yabai-macos27.rb" "$formula"
fi
brew trust --formula thevetat/mac-restore/yabai-macos27
brew install --formula thevetat/mac-restore/yabai-macos27
yabai --stop-service
brew unlink yabai
if ! brew link --force yabai-macos27; then
    brew link yabai
    yabai --start-service
    exit 1
fi
bash "$configuration/setup-scripting-addition.sh"
