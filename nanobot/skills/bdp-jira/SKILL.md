---
name: bdp-jira
description: "Cathay Pacific BDP team Jira operations. Manage DS project issues, epics, features, and tasks. Specialized for Data Science workflows with DLH (Data Lake House) integration."
metadata: {"nanobot":{"emoji":"✈️","requires":{"env":["ATLASSIAN_API_TOKEN"]}}}
---

# Cathay Pacific BDP Jira Skill

Manage Jira issues for Cathay Pacific's Business Data Platform team.

## Default Project

**DS (Data Science)** - Cathay Pacific BDP team's default project.
**DLH-prefixed epics** relate to Data Lake House initiatives.

## When to Use

- User asks to create, list, view, or update Jira issues/tasks/tickets
- User wants to search Jira using JQL
- User mentions "Jira" or specific project keys (e.g., "DS-1234")
- Planning workflows that need to save tasks to Jira

## Prerequisites

Ensure these environment variables are set:
```bash
ATLASSIAN_INSTANCE_URL=https://your-instance.atlassian.net
ATLASSIAN_EMAIL=your-email@example.com
ATLASSIAN_API_TOKEN=your_api_token
ATLASSIAN_CLOUD_ID=your_cloud_id
```

## Basic Operations

### List Issues

List open issues in DS project:
```bash
curl -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
  -H "Content-Type: application/json" \
  "$ATLASSIAN_INSTANCE_URL/rest/api/3/search?jql=project=DS AND status NOT IN (Done, Accepted) ORDER BY updated DESC"
```

### Search with JQL

Custom JQL query:
```bash
curl -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
  -H "Content-Type: application/json" \
  "$ATLASSIAN_INSTANCE_URL/rest/api/3/search?jql=YOUR_JQL_QUERY&fields=summary,status,assignee"
```

### Get Issue Details

```bash
curl -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
  -H "Content-Type: application/json" \
  "$ATLASSIAN_INSTANCE_URL/rest/api/3/issue/DS-1234"
```

### Create Issue

```bash
curl -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
  -X POST \
  -H "Content-Type: application/json" \
  -d '{
    "fields": {
      "project": {"key": "DS"},
      "summary": "Task title",
      "description": {
        "type": "doc",
        "version": 1,
        "content": [
          {
            "type": "paragraph",
            "content": [{"type": "text", "text": "Task description"}]
          }
        ]
      },
      "issuetype": {"id": "10001"}
    }
  }' \
  "$ATLASSIAN_INSTANCE_URL/rest/api/3/issue"
```

### Update Issue

```bash
curl -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
  -X PUT \
  -H "Content-Type: application/json" \
  -d '{
    "fields": {
      "summary": "Updated title"
    }
  }' \
  "$ATLASSIAN_INSTANCE_URL/rest/api/3/issue/DS-1234"
```

### Transition Issue

Move issue to "In Progress":
```bash
curl -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
  -X POST \
  -H "Content-Type: application/json" \
  -d '{"transition": {"id": "21"}}' \
  "$ATLASSIAN_INSTANCE_URL/rest/api/3/issue/DS-1234/transitions"
```

## Common JQL Patterns

**My open tasks:**
```
assignee = currentUser() AND status NOT IN (Done, Accepted)
```

**Recent updates:**
```
project = DS AND updated >= -7d ORDER BY updated DESC
```

**Epics without Done status:**
```
project = DS AND issuetype = Epic AND status NOT IN (Done, Accepted)
```

**Features under an epic:**
```
project = DS AND issuetype = Feature AND "Epic Link" = DS-9505
```

## Issue Types

Common issue types in DS project:
- **Task** (id: 10001)
- **Epic** (id: 10000)
- **Feature** (custom type)
- **Bug** (id: 10004)

## Response Parsing

Parse JSON responses with `jq`:
```bash
# Extract issue keys
jq -r '.issues[].key'

# Get summaries
jq -r '.issues[] | "\(.key): \(.fields.summary)"'

# Check status
jq -r '.issues[] | {key, status: .fields.status.name}'
```

## Error Handling

- **401**: Check ATLASSIAN_API_TOKEN is valid
- **403**: Verify user has permission to access project
- **404**: Issue key doesn't exist or no access
- **400**: Invalid JSON or missing required fields

## Tips

1. Always use `-u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN"` for authentication
2. Encode JQL queries properly for URLs (spaces → `%20`, etc.)
3. Use `fields` parameter to limit response size
4. Atlassian Doc Format (ADF) required for descriptions (see create example)
5. Get issue type IDs from `/rest/api/3/issue/createmeta`
