#!/usr/bin/env bash

# NixOS
if POLKIT_BIN=$(ls -d /nix/store/*-mate-polkit-*/libexec/polkit-mate-authentication-agent-1 2>/dev/null | head -n 1) && [ -n "$POLKIT_BIN" ]; then
    exec "$POLKIT_BIN"
# Arch Linux
elif [ -f /usr/lib/mate-polkit/polkit-mate-authentication-agent-1 ]; then
    exec /usr/lib/mate-polkit/polkit-mate-authentication-agent-1
# Fedora
elif [ -f /usr/libexec/polkit-mate-authentication-agent-1 ]; then
    exec /usr/libexec/polkit-mate-authentication-agent-1
# Void Linux (KDE / Xfce polkit agents)
elif [ -f /usr/libexec/polkit-kde-authentication-agent-1 ]; then
    exec /usr/libexec/polkit-kde-authentication-agent-1
elif [ -f /usr/libexec/xfce-polkit ]; then
    exec /usr/libexec/xfce-polkit
else
    echo "Error: mate-polkit binary not found!" >&2
    notify-send "Error: mate-polkit binary not found!"
    exit 1
fi