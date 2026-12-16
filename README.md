<!-- markdownlint-disable-next-line -->
![marketing_assets_banner](https://github.com/user-attachments/assets/b8b4ae5c-06bb-46a7-8d94-903a04595036)
[![GitHub License](https://img.shields.io/github/license/indifferentbroccoli/factorio-server-docker?style=for-the-badge&color=6aa84f)](https://https://github.com/indifferentbroccoli/factorio-server-docker/blob/main/LICENSE)
[![GitHub Release](https://img.shields.io/github/v/release/indifferentbroccoli/factorio-server-docker?style=for-the-badge&color=6aa84f)](https://https://github.com/indifferentbroccoli/factorio-server-docker/releases)
[![GitHub Repo stars](https://img.shields.io/github/stars/indifferentbroccoli/factorio-server-docker?style=for-the-badge&color=6aa84f)](https://https://github.com/indifferentbroccoli/factorio-server-docker)
[![Discord](https://img.shields.io/discord/798321161082896395?style=for-the-badge&label=Discord&labelColor=5865F2&color=6aa84f)](https://discord.gg/indifferentbroccoli)
[![Docker Pulls](https://img.shields.io/docker/pulls/indifferentbroccoli/factorio-server-docker?style=for-the-badge&color=6aa84f)](https://hub.docker.com/r/indifferentbroccoli/factorio-server-docker)

Game server hosting

Fast RAM, high-speed internet

Eat lag for breakfast

[Try our Factorio Server hosting free for 2 days!](https://indifferentbroccoli.com/factorio-server-hosting)

# Factorio Server Docker

> [!IMPORTANT]
> Using Docker Desktop with WSL2 on Windows will result in a very slow download!

## Server Requirements

| Resource | Minimum | Recommended                             |
|----------|---------|-----------------------------------------|
| CPU      | 4 cores | 4+ cores                                |
| RAM      | 1GB     | Recommend over 8GB for stable operation |
| Storage  | 5GB     | 10GB                                    |

## How to use

Copy the .env.example file to a new file called .env file. Then use either `docker compose` or `docker run`

### Docker compose

Starting the server with Docker Compose:

```yaml
services:
  factorio:
    image: indifferentbroccoli/factorio-server-docker
    restart: unless-stopped
    container_name: factorio
    stop_grace_period: 30s
    ports:
      - 34197:34197/udp
      - 34198:34198
    env_file:
      - .env.example
    volumes:
      - ./server-data:/factorio

```

Then run:

```bash
docker-compose up -d
```

### Docker Run

```bash
docker run -d \
    --restart unless-stopped \
    --name factorio \
    --stop-timeout 30 \
    -p 34197:34197/udp \
    -p 34198:34198 \
    --env-file .env \
    -v ./server-data:/factorio \
    indifferentbroccoli/factorio-server-docker
```

## Environment Variables

The following environment variables control server behavior:

| Variable                                          | Default                                                                                       | Info                                                                                                                                                |
|---------------------------------------------------|-----------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------|
| SERVER_NAME                                         | Indifferent Broccoli Facotrio Server                                                                                      | Server name in the server browser when public.                                                                                                                      |
| SERVER_PASSWORD                                                    |                                                                                                                           | Optional: Adds a password to the server.                                                                                                                                                                     |
| SAVE_NAME                                                                   | my_world                                                                                                                          | Filename of the save.                                                                                                                                                                                                             |
| PUBLIC                                                    | false                                                                                                                          | If the server shows on the in game server browser.                                                                                                                                                                    |
| UPDATE_ON_START                                   | false                                                                                         | If set to false, skips checking for server updates from factorio. The server will always be installed if the game launcher is missing. |
| SERVER_BRANCH                                     | stable                                                                                        | Version of the game as listed on https://factorio.com/download/archive/                                                                             |
| DLC_MODS                                          | elevated-rails,quality,recycler,space-age                                                     | DLCs that can be enabled on startup. It is recommended to start a new save if this list changes. `elevated-rails,quality,recycler,space-age`        |
| MAX_PLAYERS                                       | 0                                                                                             | Number of players that can join the server. Defaults to 0 which is no limit.                                                                        | 
| BACKUP_COUNT                                      | 5                                                                                             | Number of backups that will be kept on the system.                                                                                                  | 
| RCON_PORT                                                  | 34198                                                                                              | Port used for rcon connections.                                                                                                                                                       |
| RCON_PASSWORD                                                           | CHANGEME                                                                                                   | Password used for rcon connections.                                                                                                                                                                                      |
| FACTORIO_USERNAME                                                                        |                                                                                                            | Username of your factorio account. Needed for updating mods and in game server browser.                                                                                                                                                                                                                         |
| FACTORIO_TOKEN                                                                                         |                                                                                                            | Token of your factorio account. Needed for updating mods and in game server browser. Can be found under token on https://factorio.com/profile                                                                                                                                                                                                                                                                                                                |
| UPDATE_MODS_ON_START                                                                                                       | false                                                                                                           | Checks for the latest version of mods that have been added to the mods folder and tries to update them. Requires the Username and Token above.                                                                                                                                                                                                                                                                                                                                                                                                                                                              |
| UPDATE_IGNORE                                                                                                                           |                                                                                                                 | Will not update mods listed here by the mod folder name. i.e.`UPDATE_IGNORE=boblibrary,bobores`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             |
| AUTO_PAUSE                                                                                                                                        | false                                                                                                                | Sets the server to pause automatically when no one is logged in.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             |

## Configuration Files

These files are stored in your `server-data` volume (`./server-data` on the host), under `data/`. They persist across container restarts and can be edited directly while the server is stopped.

### `server-settings.json`

**Path:** `server-data/data/server-settings.json`

The main server settings file. Controls gameplay options such as PvP, loot respawn, safehouse rules, anti-cheat, player limits, and more. This file is generated by the server on first run. Edit it directly to configure anything not exposed as an environment variable.

## Generating Maps
Due to the complexity of generating maps and plethora of options and mod options, we _highly_ suggest using the in game generator. Once the map is created the save can be easily added to the container, just make sure the SAVE_NAME matches the file name you added so it loads. 

## Developer information

### Building the image

You can build the image from the Dockerfile using the following command:

```bash
docker build -t indifferentbroccoli/factorio-server-docker .
```

## Support

For issues and questions:
* GitHub Issues: [Report an issue](https://github.com/indifferentbroccoli/factorio-server-docker/issues)
* Game Server Hosting: [indifferentbroccoli.com](https://indifferentbroccoli.com)
-->
