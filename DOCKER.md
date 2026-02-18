# Docker Setup Guide

## Quick Start

### 1. Initial Setup (First Time Only)

Before running nanobot in Docker, initialize your config:

```bash
# Create config directory if it doesn't exist
mkdir -p .nanobot

# Initialize config using Docker
docker compose run --rm nanobot onboard
```

### 2. Configure API Keys

Edit your config file with your API keys:

```bash
vim .nanobot/config.json
```

Example configuration:

```json
{
  "providers": {
    "openrouter": {
      "apiKey": "sk-or-v1-xxx"
    }
  },
  "agents": {
    "defaults": {
      "model": "anthropic/claude-opus-4-5"
    }
  },
  "channels": {
    "telegram": {
      "enabled": true,
      "token": "YOUR_BOT_TOKEN",
      "allowFrom": ["YOUR_USER_ID"]
    }
  }
}
```

### 3. Start the Gateway

Run nanobot gateway (connects to Telegram/Discord/WhatsApp):

```bash
docker compose up -d
```

Check logs:

```bash
docker compose logs -f
```

### 4. Stop the Gateway

```bash
docker compose down
```

## Common Commands

### Run Single Agent Commands

```bash
# Chat with agent
docker compose run --rm nanobot agent -m "What is 2+2?"

# Check status
docker compose run --rm nanobot status

# Interactive mode
docker compose run --rm nanobot agent
```

### Cron Management

```bash
# Add a scheduled task
docker compose run --rm nanobot cron add --name "daily" --message "Good morning!" --cron "0 9 * * *"

# List scheduled tasks
docker compose run --rm nanobot cron list

# Remove a task
docker compose run --rm nanobot cron remove <job_id>
```

### WhatsApp Login (Scan QR)

```bash
# Run WhatsApp login in one terminal
docker compose run --rm -p 18790:18790 nanobot channels login

# Scan the QR code with WhatsApp → Settings → Linked Devices
```

### Channel Status

```bash
docker compose run --rm nanobot channels status
```

## Rebuilding the Image

If you make changes to the code, rebuild the image:

```bash
docker compose build
```

Or force rebuild without cache:

```bash
docker compose build --no-cache
```

## Troubleshooting

### Config Not Found

Make sure your `.nanobot` directory exists and contains `config.json`:

```bash
ls -la .nanobot/
```

### Port Already in Use

If port 18790 is already in use, edit `docker-compose.yml` and change the port mapping:

```yaml
ports:
  - "19000:18790"  # Use port 19000 on host
```

### View Logs

```bash
# Follow logs
docker compose logs -f

# View last 100 lines
docker compose logs --tail=100
```

### Container Not Starting

Check container status:

```bash
docker compose ps
```

Inspect container:

```bash
docker compose logs nanobot
```

### Permission Issues

If you encounter permission issues with the mounted volume:

```bash
sudo chown -R $USER:$USER .nanobot
```

## Advanced Configuration

### Custom Environment Variables

Edit `docker-compose.yml` to add environment variables:

```yaml
environment:
  - TZ=America/New_York
  - LOG_LEVEL=DEBUG
```

### Running Multiple Services

Uncomment the `nanobot-agent` service in `docker-compose.yml` to run both gateway and agent simultaneously:

```bash
docker compose up -d nanobot nanobot-agent
```

### Persistent Data

All data is stored in `.nanobot/` (in the project directory):
- `config.json` - Configuration
- `workspace/` - Workspace files
- `memory/` - Agent memory
- Other runtime data

This directory persists across container restarts and rebuilds.

## Production Deployment

For production use:

1. Enable security restrictions in `config.json`:
```json
{
  "tools": {
    "restrictToWorkspace": true
  }
}
```

2. Set proper `allowFrom` lists for each channel
3. Use environment variables for secrets (not recommended to store in config.json)
4. Enable log rotation in `docker-compose.yml`
5. Use a process manager like Docker Swarm or Kubernetes for automatic restarts

## Updating nanobot

```bash
# Pull latest code
git pull

# Rebuild and restart
docker compose down
docker compose build
docker compose up -d
```

## One-Click Deployment

After initial setup, you can start everything with:

```bash
docker compose up -d
```

That's it! 🚀
