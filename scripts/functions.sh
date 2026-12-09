#!/bin/bash

LogInfo()    { printf '%s\n' "$1"; }
LogWarn()    { printf '\033[1;33m%s\033[0m\n' "$1"; }
LogError()   { printf '\033[1;31m%s\033[0m\n' "$1"; }
LogSuccess() { printf '\033[1;32m%s\033[0m\n' "$1"; }
LogAction()  { printf '\033[1;36m==== %s ====\033[0m\n' "$1"; }

remote-web-call() {
    local url="$1"
    local data="$2"
    local method="${3:-POST}"
    local retry="${4:-false}"
    local web_auth="$5"

    if [ -z "$url" ]; then
        LogError "URL is required for remote web call"
        return 1
    fi

    if [ "$method" != "POST" ] && [ "$method" != "GET" ]; then
        LogError "Invalid HTTP method: $method. Only POST and GET are supported."
        return 1
    fi

    LogInfo "Making $method request to $url"

    local -a cmd=(curl -sSf --max-time 60)

    if [ "$retry" = "true" ]; then
        cmd+=(--retry 10 --retry-delay 15 --retry-connrefused)
    fi

    if [ -n "$web_auth" ]; then
        cmd+=(-u "$web_auth")
    fi

    if [ "$method" = "POST" ]; then
        cmd+=(-X POST -H "Content-Type: application/json" -d "$data")
    fi

    cmd+=("$url")

    nohup "${cmd[@]}" > /dev/null 2>&1 &
}

install() {
    LogAction "Starting server install"

    curl -fSL "https://factorio.com/get-download/${SERVER_BRANCH:-stable}/headless/linux64" \
        | tar -vxJ -C /factorio --strip-components=1

    chmod +x /factorio/bin/factorio/factorio 2>/dev/null

    LogSuccess "Server install complete"
}

dlc_toggle() {
    LogAction "Starting space age DLC check"
    local mod_list="/factorio/mods/mod-list.json"
    local ENABLED_MODS="${DLC_MODS:-all}"
    
    jq --arg mods "$ENABLED_MODS" '
    ["elevated-rails","quality","recycler","space-age"] as $managed
    | ($mods | split(",") | map(gsub("^\\s+|\\s+$"; "")) | map(select(length > 0))) as $on
    | .mods |= map(
        if .name == "base" then .enabled = true
        elif (.name | IN($managed[])) then .enabled = (.name | IN($on[]))
        else .
        end
    )' "$mod_list" > "$mod_list.tmp" && mv "$mod_list.tmp" "$mod_list"

    LogInfo "DLC enabled: ${ENABLED_MODS}"
}

check_or_create_save() {
    LogAction "Checking for save"

    if [ ! -f "/factorio/saves/${SAVE_NAME:-my_world}.zip" ]; then
        LogInfo "No existing save found, creating new one"
        /factorio/bin/x64/factorio --create /factorio/saves/${SAVE_NAME:-my_world}.zip
    else
        LogInfo "Existing save found"
    fi
}

check_or_create_settings() {
    LogAction "Checking for settings"

    if [ ! -f "/factorio/data/server-settings.json" ]; then
        LogInfo "No existing settings found, creating new one"
        cp /factorio/data/server-settings.example.json /factorio/data/server-settings.json
    else
        LogInfo "Existing settings found"
    fi
}

update_max_players() {
    local max_players="${MAX_PLAYERS:-0}"
    if [ "$max_players" -gt 0 ]; then
        LogAction "Setting max players to $max_players"
        jq --argjson max_players "$max_players" '.max_players = $max_players' /factorio/data/server-settings.json > /factorio/data/server-settings.json.tmp \
            && mv /factorio/data/server-settings.json.tmp /factorio/data/server-settings.json
    fi
}

create_backup() {
    LogAction "Creating backup of save"
    local timestamp
    timestamp=$(date +%Y%m%d_%H%M%S)
    local backup_file="/factorio/backup/${SAVE_NAME}_${timestamp}.zip"
    cp "/factorio/saves/${SAVE_NAME}.zip" "$backup_file"
    LogInfo "Backup created at $backup_file"
}

config_rcon() {
    if [ -z "${RCON_PASSWORD}" ]; then
        LogError "RCON_PASSWORD is not set. Set it in your environment variables."
        return 1
    elif [ "${RCON_PASSWORD}" = "CHANGEME" ]; then
        LogWarn "RCON_PASSWORD still default, please update."
    fi

    LogAction "Configuring RCON settings"
    cat >/home/factorio/server/rcon.yml  <<EOL
default:
    address: "127.0.0.1:${RCON_PORT}"
    password: "${RCON_PASSWORD}"
EOL
}

rotate_backups() {
    local backup_count=${BACKUP_COUNT:-5}
    backup_count=$(ls /factorio/backup/${SAVE_NAME}_*.zip 2>/dev/null | wc -l)
    if [ "$backup_count" -gt "$backup_count" ]; then
        LogInfo "Rotating backups, keeping only the last $backup_count"
        ls -t /factorio/backup/${SAVE_NAME}_*.zip | tail -n +$((backup_count + 1)) | xargs rm -f
    fi
}

create_rotate_backup() {
    create_backup
    rotate_backups
}

rcon-call() {
  local args="$1"
  rcon-cli -c /home/steam/server/rcon.yml "$args"
}