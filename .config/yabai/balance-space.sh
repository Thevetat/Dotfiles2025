#!/usr/bin/env bash
set -uo pipefail

space=$(yabai -m query --spaces --space) || exit 1
index=$(jq -er '.index' <<< "$space") || exit 1

function needs_retile() {
  yabai -m query --windows --space "$index" | jq -e --argjson space "$space" '
    def tileable:
      .subrole == "AXStandardWindow" and ."has-ax-reference" and
      ."is-visible" and ."can-move" and ."can-resize" and
      (."is-floating" or ."is-sticky" or ."is-native-fullscreen" or
       ."is-minimized" or ."is-hidden" or ."is-grabbed" | not);

    $space.type == "bsp" and ($space."is-native-fullscreen" | not) and
    any(.[]; tileable and .space == $space.index and
      ."split-type" == "none" and ."stack-index" == 0 and
      .id != $space."first-window" and .id != $space."last-window")
  ' > /dev/null
}

if needs_retile; then
  yabai -m space "$index" --layout bsp
fi

yabai -m space "$index" --balance
