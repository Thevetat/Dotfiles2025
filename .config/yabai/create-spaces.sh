#!/bin/bash
set -Eeuo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
MAIN_DISPLAY_UUID="65E0B0AF-B1C4-4004-B90B-54D2CDFB772D"
LAPTOP_DISPLAY_UUID="37D8832A-2D66-02CA-B9F7-8F30A301B230"
SPACES_PER_DISPLAY=4
LOCK_DIRECTORY="${TMPDIR:-/tmp}/yabai-spaces-$UID.lock"

mkdir "$LOCK_DIRECTORY" 2>/dev/null || exit 0
trap 'rmdir "$LOCK_DIRECTORY"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
exec >>/tmp/yabai_space_management.log 2>&1
trap 'printf "%s: Space setup failed at line %s\n" "$(date)" "$LINENO"' ERR

function desktop_spaces() {
    yabai -m query --spaces --display "$1" |
        jq '[.[] | select(."is-native-fullscreen" == false)] | sort_by(.index)'
}

function wait_for_count() {
    local display="$1" expected="$2" attempt count
    for ((attempt = 0; attempt < 30; attempt++)); do
        count="$(desktop_spaces "$display" | jq 'length')"
        [[ "$count" -eq "$expected" ]] && return 0
        sleep 0.1
    done
    printf 'Display %s: expected %s Spaces, found %s\n' "$display" "$expected" "$count"
    return 1
}

function arrange_displays() {
    local displays main x y argument attempt
    local arguments=()
    displays="$(yabai -m query --displays)"
    main="$(jq -c --arg uuid "$MAIN_DISPLAY_UUID" '.[] | select(.uuid == $uuid)' <<<"$displays")"
    [[ -n "$main" ]] || return 0
    x="$(jq '.frame.x | round' <<<"$main")"
    y="$(jq '.frame.y | round' <<<"$main")"
    [[ "$x" -ne 0 || "$y" -ne 0 ]] || return 0

    while IFS= read -r argument; do
        arguments+=("$argument")
    done < <(jq -r --argjson x "$x" --argjson y "$y" \
        '.[] | "id:\(.uuid) origin:(\((.frame.x - $x) | round),\((.frame.y - $y) | round))"' <<<"$displays")
    displayplacer "${arguments[@]}"

    for ((attempt = 0; attempt < 30; attempt++)); do
        if yabai -m query --displays | jq -e --arg uuid "$MAIN_DISPLAY_UUID" \
            '.[] | select(.uuid == $uuid and .frame.x == 0 and .frame.y == 0)' >/dev/null; then
            return 0
        fi
        sleep 0.1
    done
    return 1
}

function resize_desktop_count() {
    local display="$1" spaces count source target window windows
    spaces="$(desktop_spaces "$display")"
    count="$(jq 'length' <<<"$spaces")"

    while [[ "$count" -lt "$SPACES_PER_DISPLAY" ]]; do
        printf 'Creating a Space on display %s\n' "$display"
        yabai -m space --create "$display"
        count=$((count + 1))
        wait_for_count "$display" "$count"
    done

    while [[ "$count" -gt "$SPACES_PER_DISPLAY" ]]; do
        spaces="$(desktop_spaces "$display")"
        source="$(jq '.[-1].index' <<<"$spaces")"
        target="$(jq --argjson count "$SPACES_PER_DISPLAY" '.[$count - 1].index' <<<"$spaces")"
        windows="$(yabai -m query --windows --space "$source" | jq -r '.[] | select(."is-sticky" == false and ."can-move" == true) | .id')"
        while IFS= read -r window; do
            [[ -n "$window" ]] || continue
            yabai -m window "$window" --space "$target"
        done <<<"$windows"
        printf 'Removing extra Space %s from display %s\n' "$source" "$display"
        yabai -m space --destroy "$source"
        count=$((count - 1))
        wait_for_count "$display" "$count"
    done
}

function label_desktops() {
    local displays display uuid role index ordinal spaces
    displays="$(yabai -m query --displays)"
    while IFS=$'\t' read -r display uuid; do
        case "$uuid" in
            "$MAIN_DISPLAY_UUID") role=main ;;
            "$LAPTOP_DISPLAY_UUID") role=laptop ;;
            *) role="display-$display" ;;
        esac
        yabai -m display "$display" --label "$role"
        spaces="$(desktop_spaces "$display" | jq -r '.[].index')"
        ordinal=1
        while IFS= read -r index; do
            yabai -m space "$index" --label "$role-$ordinal"
            ordinal=$((ordinal + 1))
        done <<<"$spaces"
    done < <(jq -r '.[] | [.index, .uuid] | @tsv' <<<"$displays")
}

function assign_apps() {
    local displays main secondary
    displays="$(yabai -m query --displays)"
    main="$(jq -r '([.[] | select(.label == "main")][0] // .[0]).label' <<<"$displays")"
    secondary="$(jq -r --arg main "$main" '([.[] | select(.label == "laptop")][0].label) // $main' <<<"$displays")"
    yabai -m rule --add label=arc-space app='^Arc$' space="$main-1"
    yabai -m rule --add label=discord-space app='^Discord$' space="$secondary-3"
    yabai -m rule --add label=spotify-space app='^Spotify$' space="$secondary-4"
    yabai -m rule --apply discord-space
    yabai -m rule --apply spotify-space
}

printf '%s: Organizing four Spaces per display\n' "$(date)"
arrange_displays
displays="$(yabai -m query --displays | jq -r '.[].index')"
for display in $displays; do
    resize_desktop_count "$display"
done
label_desktops
assign_apps
if command -v sketchybar >/dev/null 2>&1; then
    sketchybar --trigger space_change --trigger windows_on_spaces
fi
printf '%s: Space setup complete\n' "$(date)"
