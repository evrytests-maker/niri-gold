#!/usr/bin/env bash

SAVE_DIR="$HOME/Videos"
PID_FILE="${XDG_RUNTIME_DIR:?}/recording_pid"
TIME_FILE="${XDG_RUNTIME_DIR:?}/recording_time"
mkdir -p "$SAVE_DIR"

stop_recording() {
    if [ -f "$PID_FILE" ]; then
        PID=$(cat "$PID_FILE")
        kill -INT "$PID" 2>/dev/null || true
        while ps -p "$PID" > /dev/null 2>&1; do sleep 0.1; done

        rm -f "$PID_FILE"
        rm -f "$TIME_FILE"
        notify-send -u normal "Recording System" "Saved Video" -i video-display
    fi
}

start_recording() {
    options="󰑊 Only Sound\n󰍬 Micro and Sound\n󰔊 No Sound"

    chosen=$(echo -e "$options" | rofi -dmenu -i -p "Select Mode:" \
    -theme-str "window { width: 35%; }")

    if [ -z "$chosen" ]; then
        exit 0
    fi

    FILENAME="recording_$(date +%Y%m%d_%H%M%S).mp4"
    FILEPATH="$SAVE_DIR/$FILENAME"

    if command -v wl-screenrec >/dev/null 2>&1; then
        case "$chosen" in
            *"Only Sound")
                wl-screenrec --audio --audio-device default.monitor -f "$FILEPATH" &
                MSG="Recording: System Audio"
                ;;
            *"Micro and Sound")
                # Record audio from the default device (usually the microphone).
                # If you want to mix both game audio + mic, you need to set up loopback on Pipewire.
                wl-screenrec --audio -f "$FILEPATH" &
                MSG="Recording: Microphone/Default"
                ;;
            *"No Sound")
                # Only record the screen, no audio.
                wl-screenrec -f "$FILEPATH" &
                MSG="Recording: No Sound"
                ;;
        esac
    elif command -v wf-recorder >/dev/null 2>&1; then
        case "$chosen" in
            *"Only Sound"|*"Micro and Sound")
                wf-recorder --audio -f "$FILEPATH" &
                MSG="Recording: Audio (wf-recorder)"
                ;;
            *"No Sound")
                wf-recorder -f "$FILEPATH" &
                MSG="Recording: No Sound (wf-recorder)"
                ;;
        esac
    else
        notify-send -u critical "Recording System" "Neither wf-recorder nor wl-screenrec is installed"
        exit 1
    fi

    echo $! > "$PID_FILE"
    notify-send -u critical "Recording System" "$MSG" -i video-display -t 3000

    SEC=0
    while [ -f "$PID_FILE" ] && ps -p "$(cat "$PID_FILE")" > /dev/null 2>&1; do
        MIN=$((SEC / 60))
        S=$((SEC % 60))
        printf "%02d:%02d" "$MIN" "$S" > "$TIME_FILE"
        sleep 1
        SEC=$((SEC + 1))
    done

    rm -f "$PID_FILE" "$TIME_FILE"
}

if [ -f "$PID_FILE" ]; then
    stop_recording
else
    start_recording
fi
