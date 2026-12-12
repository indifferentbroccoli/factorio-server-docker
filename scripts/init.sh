#!/bin/bash
source "/home/factorio/server/functions.sh"

SAVE_NAME="${SAVE_NAME:-my_world}"
SAVE_FILE="/factorio/saves/${SAVE_NAME}.zip"
RCON_PORT="${RCON_PORT:-34198}"

cat /branding

if [ ! -w "$SERVER_DIR" ]; then
  LogError "$SERVER_DIR is not writable by user $(id -u):$(id -g)"
  LogError "Give the folder you mounted to that user, e.g. sudo chown -R $(id -u):$(id -g) ./server-data"
  exit 1
fi

mkdir -p /factorio/backup

if [ ! -f "/factorio/bin/x64/factorio" ]; then
    LogWarn "factorio server not found in server-files, forcing install regardless of UPDATE_ON_START"
    install
elif [ "${UPDATE_ON_START:-false}" = "true" ]; then
    install
else
    LogWarn "UPDATE_ON_START is set to false, skipping server update from Steam"
fi

config_rcon

dlc_toggle

check_or_create_save

check_or_create_settings

check_and_apply_token

update_server_info

update_mods

create_rotate_backup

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