#!/bin/bash
source "/home/factorio/server/functions.sh"

mkdir -p /factorio/backup

chown -R factorio:factorio /factorio /home/factorio/

cat /branding

if [ ! -f "/factorio/bin/x64/factorio" ]; then
    LogWarn "factorio server not found in server-files, forcing install regardless of UPDATE_ON_START"
    install
elif [ "${UPDATE_ON_START:-false}" = "true" ]; then
    install
else
    LogWarn "UPDATE_ON_START is set to false, skipping server update from Steam"
fi

term_handler() {
    if ! shutdown_server; then
        # Does not save
        kill -SIGTERM "$(pidof factorio)"
    fi
    tail --pid="$killpid" -f 2>/dev/null
}

trap 'term_handler' SIGTERM

# Start the server
./start.sh &

# Process ID of su
killpid="$!"
wait "$killpid"