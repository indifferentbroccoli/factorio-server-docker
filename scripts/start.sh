#!/bin/bash
source "/home/factorio/server/functions.sh"

cd /factorio || exit
  
args=(
  --start-server-load-latest
  --server-settings "./data/server-settings.json"
  --rcon-port "$RCON_PORT"
  --rcon-password "$RCON_PASSWORD"
)

LogAction "Starting server"
./bin/x64/factorio "${args[@]}"
