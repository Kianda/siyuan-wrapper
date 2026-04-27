# SiYuan - Self-Hosted Docker Setup

A minimal Docker Compose setup for self-hosting [SiYuan](https://github.com/siyuan-note/siyuan), a local-first personal knowledge management system.

## Prerequisites

- Docker and Docker Compose installed
- Bash shell

## Setup

Clone the repo, create the .env file, edit it and then `./cmd_start.sh`

```bash
cp .env.example .env
```

### Configuration

| Variable | Description |
| --- | --- |
| `IMAGE_TAG` | SiYuan image tag (e.g. `latest` or a specific version like `v3.1.0`) |
| `USER_TIMEZONE` | Your timezone (e.g. `Europe/Rome`) |
| `SIYUAN_ACCESS_AUTH_CODE` | Password to access the SiYuan UI |
| `BACKUP_DIR` | Absolute path where backups will be stored |
| `BACKUPS_KEEP_COUNT` | Number of backups to keep (`0` = keep all) |

> `USER_PUID` and `USER_GUID` are set automatically at startup from the current user - do not set them manually.

## Usage

**Start**
```bash
./cmd_start.sh
```
Prompts for a backup if the workspace is non-empty, starts the container, waits for SiYuan to be ready, and prints the current vs latest version.

Access at: `http://localhost:6806`

**Stop**
```bash
./cmd_stop.sh
```

**Backup** (can also be run standalone)
```bash
./cmd_backup.sh
```
Stops the container, creates a timestamped `.tar.gz` archive of the workspace, then rotates old backups according to `BACKUPS_KEEP_COUNT`.

## Updating

To update SiYuan to a newer version:

1. Set the desired version tag in `.env` (or leave `IMAGE_TAG=latest`)
2. Pull the new image:
   ```bash
   docker compose pull
   ```
3. Restart:
   ```bash
   ./cmd_start.sh
   ```

The start script will show your current version alongside the latest available version so you can confirm the update applied.

## Workspace data

All SiYuan data is stored in `./workspace/`, which is bind-mounted into the container. It is never removed by `docker compose down`.

## Adding MCPs

Get your API token from SiYuan: **Settings → About → API Token**

### Claude Code

Register the [siyuan-mcp](https://hub.docker.com/r/zhizhiqq/siyuan-mcp) server ([source](https://github.com/xgq18237/siyuan_mcp_server)) with Claude Code:

```bash
claude mcp remove siyuan-mcp; claude mcp add --scope user siyuan-mcp docker -- run -i --rm --network=host -e SIYUAN_HOST=127.0.0.1 -e SIYUAN_PORT=6806 -e SIYUAN_TOKEN=<your-token-here> zhizhiqq/siyuan-mcp:latest
```

- `--scope user` makes the MCP available across all your projects
- `--network=host` lets the container reach SiYuan on localhost
- Replace `<your-token-here>` with your actual API token
