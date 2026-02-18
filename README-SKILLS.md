# Enabling GitHub, tmux, summarize, and Cathay BDP Skills

## Overview
The GitHub, tmux, summarize, and Cathay Pacific BDP Jira skills are now enabled in the Docker container with the necessary dependencies installed.

## Prerequisites
- Docker and Docker Compose installed
- GitHub Personal Access Token (for GitHub skill)
- API keys for summarize skill (Gemini, OpenAI, or Anthropic)
- Cathay Pacific Jira credentials (for BDP team workflows)

## Setting up GitHub Token

1. **Generate a GitHub token** at https://github.com/settings/tokens
   - Scopes needed: `repo`, `read:org`, `workflow`

2. **Create a `.env` file** in the project root:
   ```bash
   echo "GITHUB_TOKEN=your_github_token_here" > .env
   ```

3. **Test the skills**:
   ```bash
   docker compose run --rm nanobot agent -m "list my GitHub repositories"
   ```

## Using tmux Skill

The tmux skill is available for managing interactive terminal sessions:

```bash
docker compose run --rm nanobot agent -m "create a tmux session and run python"
```

## Using summarize Skill

The summarize skill can extract and summarize content from URLs, videos, and files. It will automatically use the same API keys you've configured for nanobot's LLM providers.

**Option 1: Use your existing nanobot LLM configuration**

If you already have API keys configured in `.env` for nanobot (like `OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, etc.), the summarize skill will automatically use them:

```bash
# Just run - it uses your existing config!
docker compose run --rm nanobot agent -m "summarize https://example.com"
```

**Option 2: Set API keys specifically for this session**

```bash
# Use Gemini (recommended, has free tier)
GEMINI_API_KEY=your_key docker compose run --rm nanobot agent -m "summarize https://example.com"

# Or use OpenAI
OPENAI_API_KEY=your_key docker compose run --rm nanobot agent -m "summarize this YouTube video: https://youtu.be/VIDEO_ID"
```

## Using Cathay BDP Jira Skills

The BDP Jira skills enable project management workflows specific to Cathay Pacific's Business Data Platform team.

### Setup Cathay Jira Credentials

Add Jira credentials to `.env`:
```bash
ATLASSIAN_INSTANCE_URL=https://your-instance.atlassian.net
ATLASSIAN_EMAIL=your-email@example.com
ATLASSIAN_API_TOKEN=your_api_token
ATLASSIAN_CLOUD_ID=your_cloud_id
```

### Basic BDP Jira Operations

```bash
# List open issues in DS project
docker compose run --rm nanobot agent -m "list my open tasks in DS project"

# Create a task in DS project
docker compose run --rm nanobot agent -m "create a DS task for implementing data pipeline"

# View task details
docker compose run --rm nanobot agent -m "show me details of DS-1234"
```

### BDP Planning Workflow

Create comprehensive plans for BDP team and save to DS project:

```bash
docker compose run --rm nanobot agent -m "create a plan for adding payment integration to the API and save it to Jira"
```

The planning workflow will:
1. Research your codebase
2. Create a detailed implementation plan
3. Let you review and refine
4. Save to Jira with proper epic/feature linking
5. Create a development branch

## Testing the Setup

Verify both skills are working:

```bash
# Test GitHub skill
GITHUB_TOKEN=your_token docker compose run --rm nanobot agent -m "show my GitHub user info using gh"

# Test tmux skill
docker compose run --rm nanobot agent -m "list all tmux sessions"
```

## Environment Variables

The following environment variables are configured in `docker-compose.yml`:
- `GITHUB_TOKEN`: GitHub Personal Access Token (set via .env file)
- `NANOBOT_TMUX_SOCKET_DIR`: Directory for tmux sockets (default: /tmp/nanobot-tmux-sockets)

**For the summarize skill:**
The skill automatically uses API keys from your `.env` file. Supported keys:
- `GEMINI_API_KEY`: Google Gemini API key (recommended, free tier available)
- `OPENAI_API_KEY`: OpenAI API key
- `ANTHROPIC_API_KEY`: Anthropic Claude API key
- `XAI_API_KEY`: xAI API key

**For Cathay BDP Jira skills:**
Required credentials for Cathay Pacific Jira in `.env`:
- `ATLASSIAN_INSTANCE_URL`: Cathay Pacific Atlassian instance URL
- `ATLASSIAN_EMAIL`: Your Cathay Pacific Atlassian email
- `ATLASSIAN_API_TOKEN`: Your Jira API token
- `ATLASSIAN_CLOUD_ID`: Cathay Pacific Atlassian cloud ID

**Note:** You can use the same API keys for both nanobot and the summarize skill - just add them to your `.env` file once!

## Troubleshooting

If skills aren't working:
1. Rebuild the Docker image: `docker compose build --no-cache`
2. Verify environment variables: `docker compose config`
3. Check binaries are installed: `docker compose run --rm --entrypoint sh nanobot -c "which gh && which tmux && which summarize"`
