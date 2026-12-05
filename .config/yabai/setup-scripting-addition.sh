#!/bin/bash
set -euo pipefail

binary="/opt/homebrew/bin/yabai"
temporary_rule="$(mktemp)"
trap 'rm -f "$temporary_rule"' EXIT
digest="$(shasum -a 256 "$binary" | cut -d ' ' -f 1)"
printf '%s ALL=(root) NOPASSWD: sha256:%s %s --load-sa\n' \
    "$(id -un)" "$digest" "$binary" >"$temporary_rule"

sudo /usr/sbin/visudo -cf "$temporary_rule"
sudo /usr/bin/install -o root -g wheel -m 0440 "$temporary_rule" /private/etc/sudoers.d/yabai
sudo /usr/sbin/visudo -c
sudo "$binary" --load-sa
loaded=false
for attempt in 1 2 3 4 5; do
    sleep 1
    if sudo "$binary" --load-sa; then
        loaded=true
        break
    fi
done
[[ "$loaded" == true ]] || exit 1
"$binary" --start-service
