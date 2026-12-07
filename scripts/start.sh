#!/bin/bash
source "/home/factorio/server/functions.sh"

SAVE_NAME="${SAVE_NAME:-my_world}"
SAVE_FILE="/factorio/saves/${SAVE_NAME}.zip"

LogAction "Configuring RCON settings"
cat >/home/steam/server/rcon.yml  <<EOL
default:
  address: "127.0.0.1:${RCON_PORT}"
  password: "${RCON_PASSWORD}"
EOL

dlc_toggle

check_or_create_save

check_or_create_settings

update_max_players

create_rotate_backup

cd /factorio || exit

LogAction "Starting server"
./bin/x64/factorio --start-server-load-latest \
  --server-settings ./data/server-settings.json
