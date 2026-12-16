#!/bin/bash
source "/home/factorio/server/functions.sh"

cd /factorio || exit

args=(
  --start-server "$SAVE_NAME"
  --server-settings "/factorio/data/server-settings.json"
  --rcon-port "$RCON_PORT"
  --rcon-password "$RCON_PASSWORD"
)

LogAction "Starting server"
/factorio/bin/x64/factorio "${args[@]}"
