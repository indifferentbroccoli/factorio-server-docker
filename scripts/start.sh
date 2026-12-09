#!/bin/bash
source "/home/factorio/server/functions.sh"

SAVE_NAME="${SAVE_NAME:-my_world}"
SAVE_FILE="/factorio/saves/${SAVE_NAME}.zip"
RCON_PORT="${RCON_PORT:-34198}"

config_rcon

dlc_toggle

check_or_create_save

check_or_create_settings

update_max_players

create_rotate_backup

cd /factorio || exit
  
args=(
  --start-server-load-latest
  --server-settings "./data/server-settings.json"
  --rcon-port "$RCON_PORT"
  --rcon-password "$RCON_PASSWORD"
)

LogAction "Starting server"
./bin/x64/factorio "${args[@]}"
