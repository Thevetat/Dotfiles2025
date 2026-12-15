if [ -f /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

if [ -d /opt/homebrew/share/zsh/site-functions ]; then
  fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
fi

export PATH="$HOME/.codeium/windsurf/bin:$PATH"
export PATH="$HOME/.opencode/bin:$PATH"
export DOCKER_HOST="unix:///$HOME/Library/Containers/com.docker.docker/Data/docker.raw.sock"

alias clipboard-copy='pbcopy'
alias clipboard-paste='pbpaste'
alias f.='open .'
alias unlock='security unlock-keychain ~/Library/Keychains/login.keychain-db'
alias pi-bridge='launchctl kickstart -k gui/$(id -u)/com.pi.chrome-research-bridge 2>/dev/null || launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.pi.chrome-research-bridge.plist'
alias pi-bridge-stop='launchctl bootout gui/$(id -u)/com.pi.chrome-research-bridge'
alias pi-bridge-logs='tail -f ~/Library/Logs/pi-chrome-research-bridge.log ~/Library/Logs/pi-chrome-research-bridge.err.log'
