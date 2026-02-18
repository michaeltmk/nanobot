# Migration Plan: cx-copilot → nanobot

## Overview

Migrating GitHub Copilot agents and skills to nanobot format with proper MCP integration.

## Key Differences

| Aspect | cx-copilot (VS Code) | nanobot |
|--------|---------------------|---------|
| **Agent Pattern** | Separate `.agent.md` files with handoffs | Skills with spawn tool for sub-tasks |
| **Tool Access** | MCP servers (GitHub, Jira) | Native tools + External MCP via proxy |
| **GitHub** | GitHub MCP | Native `gh` CLI skill |
| **Jira** | Atlassian MCP | Need MCP server setup |
| **Format** | ChatAgent YAML | Skill YAML + Markdown |

## Migration Strategy

### Phase 1: Jira REST API Integration ✅
- Use direct Jira REST API calls via curl
- Configure environment variables for authentication
- No MCP server needed (simpler setup)

### Phase 2: Create Jira Skills ✅
Convert cx-copilot skills to nanobot format:
- `jira-default.md` → `nanobot/skills/jira/SKILL.md`
- `jira-plan-automate.md` → `nanobot/skills/jira-planning/SKILL.md`

### Phase 3: Convert Agents to Skills ✅
Transform agent workflows into nanobot skills:
- `JiraPlan.agent.md` → `nanobot/skills/plan-to-jira/SKILL.md`
  - Use spawn tool for sub-agents
  - Use native GitHub skill instead of GitHub MCP
  - Use Jira MCP via proxy
- `Implement.agent.md` → `nanobot/skills/jira-implement/SKILL.md`
  - Focus on implementation workflow
  - Git operations via native tools

### Phase 4: Testing ✅
- Test Jira skill with MCP
- Test planning workflow
- Test implementation workflow
- Document examples

## Technical Details

### 1. Jira Integration Approach

**Direct REST API calls** instead of MCP server:
- Simpler setup (no additional services)
- Works natively with nanobot's exec tool
- Standard curl commands with basic auth
- Full Jira REST API v3 access

Example:
```bash
curl -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
  "$ATLASSIAN_INSTANCE_URL/rest/api/3/search?jql=project=DS"
```

### 2. Agent → Skill Conversion Pattern

**Before (Agent with handoffs):**
```yaml
---
name: jira-plan-agent
tools: ['github/*', 'com.atlassian/*']
handoffs:
  - label: Save to Jira
    agent: agent
---
```

**After (Skill with spawn):**
```yaml
---
name: plan-to-jira
description: Research and create Jira tasks from plans
metadata: {"nanobot":{"emoji":"📋","requires":{"bins":["gh"]}}}
---

# Plan to Jira

Use spawn tool for background research:
\`\`\`python
spawn(
    task="Research codebase and gather context",
    label="Context gathering"
)
\`\`\`

Use gh CLI for GitHub operations:
\`\`\`bash
gh repo view owner/repo
gh issue list
\`\`\`
```

### 3. MCP vs Direct API

**Why Direct API instead of MCP:**
- ✅ Nanobot doesn't have native MCP client support
- ✅ Direct REST API is simpler and more transparent
- ✅ No additional services to manage
- ✅ Works with existing nanobot exec tool
- ✅ Full control over API calls and error handling
- ✅ Easier to debug (just curl commands)

All Jira operations use standard REST API with basic auth.

### 4. Skill Structure Mapping

```
cx-copilot/                          nanobot/skills/
├── agents/                          
│   ├── JiraPlan.agent.md     →     ├── plan-to-jira/SKILL.md
│   └── Implement.agent.md    →     └── jira-implement/SKILL.md
└── skills/
    ├── jira-default.md       →     ├── jira/SKILL.md
    └── jira-plan-automate.md →     └── jira-planning/SKILL.md
```

## Implementation Steps

### Step 1: Set Up Jira MCP Server

1. Update docker-compose.yml with Jira MCP service
2. Add required environment variables to .env
3. Test MCP server connectivity

### Step 2: Create Jira Base Skill

Create `nanobot/skills/jira/SKILL.md`:
- Basic Jira operations
- Issue creation/listing/updating
- JQL search patterns
- Default project (DS)

### Step 3: Create Jira Planning Skill

Create `nanobot/skills/jira-planning/SKILL.md`:
- Epic and feature selection workflow
- Task creation with proper fields
- Link handling (web links, epic links)
- Confirmation gates

### Step 4: Create Planning Workflow Skill

Create `nanobot/skills/plan-to-jira/SKILL.md`:
- Research phase (use spawn)
- Plan creation
- Save to Jira (use jira-planning skill)
- Branch creation (use gh CLI)

### Step 5: Create Implementation Skill

Create `nanobot/skills/jira-implement/SKILL.md`:
- Fetch Jira task
- Repository setup
- Implementation workflow
- PR creation
- Jira status update

## Environment Variables Needed

```bash
# Jira MCP Server
ATLASSIAN_INSTANCE_URL=https://your-instance.atlassian.net
ATLASSIAN_EMAIL=your-email@example.com
ATLASSIAN_API_TOKEN=your_jira_api_token
ATLASSIAN_CLOUD_ID=your_cloud_id

# Already configured
GITHUB_TOKEN=your_github_token
OPENAI_API_KEY=your_openai_key (or other LLM provider)
```

## Testing Plan

1. **Jira Skill Test:**
   ```bash
   docker compose run --rm nanobot agent -m "list open tasks in DS project"
   ```

2. **Planning Test:**
   ```bash
   docker compose run --rm nanobot agent -m "create a plan for implementing user authentication feature and save it to Jira"
   ```

3. **Implementation Test:**
   ```bash
   docker compose run --rm nanobot agent -m "implement Jira task DS-1234"
   ```

## Benefits After Migration

1. ✅ **Unified Platform**: All skills in one place
2. ✅ **Docker Integration**: Everything runs in containers
3. ✅ **Reusable Skills**: Modular, composable skills
4. ✅ **Better Tooling**: Native GitHub CLI + MCP Jira
5. ✅ **Easier Maintenance**: Standard nanobot format

## Next Actions

Ready to proceed with:
1. ✅ Set up Jira MCP server in docker-compose
2. ✅ Create base Jira skill
3. ✅ Create planning skills
4. ✅ Test full workflow
5. ✅ Document usage examples

Proceed?
