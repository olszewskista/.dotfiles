#!/usr/bin/env bash

# Lid events need their own inhibitor. All inhibitors end when Hyprlock exits.
systemd-inhibit --what=idle:sleep:handle-lid-switch --who=wlogout --why="Keep working with the display off" \
    hyprlock --grace 0 &
locker=$!

blank_display() {
    # A key release can wake the panel. Let the shortcut and lock animation finish.
    sleep 1
    for ((i = 0; i < 50; i++)); do
        kill -0 "$locker" 2>/dev/null || return
        [[ $(hyprctl locked) == true ]] && break
        sleep 0.1
    done

    for attempt in 1 2; do
        kill -0 "$locker" 2>/dev/null && [[ $(hyprctl locked) == true ]] || return
        hyprctl dispatch 'hl.dsp.dpms({ action = "off" })'
        sleep 0.7
        hyprctl -j monitors | jq -e 'all(.[]; .dpmsStatus == false)' >/dev/null && return
    done
    logger -t wlogout "Display still on after two attempts"
}

blank_display
wait "$locker" || notify-send -u critical "Display off" "Could not keep the session locked and awake."
