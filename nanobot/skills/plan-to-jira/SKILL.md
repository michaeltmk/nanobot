---
name: plan-to-jira
description: "Research codebase, create actionable plans, and save them to Jira with proper epic/feature linking. Use when user wants to plan work and track it in Jira."
metadata: {"nanobot":{"emoji":"📋","requires":{"bins":["gh"],"env":["ATLASSIAN_API_TOKEN"]}}}
---

# Plan to Jira Workflow

Create comprehensive plans and save them to Jira as properly linked tasks.

## When to Use

- User requests a plan for a feature/task and wants to track it in Jira
- User asks to "save plan to Jira" or "create Jira tasks from plan"
- Planning workflow needs epic and feature organization

## CRITICAL: You Are a PLANNING Agent, NOT Implementation

**STOP IMMEDIATELY if you consider starting implementation.** Your sole responsibility is:
1. Research and gather context
2. Create actionable plans
3. Save plans to Jira

**NEVER** edit code, create files, or implement features. Hand off to implementation after saving to Jira.

## Workflow

### Phase 0: Repository Verification

**MANDATORY**: Verify repository access before planning:

```bash
# Get repository info
gh repo view OWNER/REPO --json name,defaultBranchRef

# List branches to verify access
gh api repos/OWNER/REPO/branches | jq -r '.[].name'

# Verify dev branch exists
gh api repos/OWNER/REPO/git/ref/heads/dev
```

If repository access fails, STOP and ask user to verify repository name and permissions.

### Phase 1: Context Gathering

Use spawn tool for autonomous research:

```bash
spawn(
    task="Research the codebase for [feature/task]. Analyze:
    1. Current architecture and file structure
    2. Existing similar implementations
    3. Dependencies and imports used
    4. Coding patterns and conventions
    5. Potential challenges or constraints
    
    Return a comprehensive context report.",
    label="Context Research"
)
```

**If spawn tool unavailable**, run research manually:
- Use `semantic_search` to find related code
- Use `grep_search` for patterns and imports
- Use `read_file` to understand key files
- Use `list_dir` to explore structure

### Phase 2: Present Draft Plan

After research, create a concise plan following this structure:

```markdown
# [Feature/Task Name]

## Overview
Brief description of what will be implemented

## Steps
1. **[Step 1 Title]**
   - Specific action items
   - Files to create/modify
   - Expected outcome

2. **[Step 2 Title]**
   - Specific action items
   - Expected outcome

...

## Technical Details
- Key files involved
- Dependencies needed
- Integration points

## Success Criteria
- How to verify completion
- Testing strategy

## Repository
https://github.com/OWNER/REPO
```

**MANDATORY**: Pause for user feedback. Frame as "draft for review".

### Phase 3: Iterate on Feedback

When user provides feedback:
- Gather additional context as needed
- Refine the plan
- Present updated version
- Loop until user approves

**DO NOT** proceed to Phase 4 until user explicitly approves the plan.

### Phase 4: Save Plan to Jira

Once user approves and requests Jira creation, follow this sequential workflow:

#### Step 4.1: Get Authentication Info

```bash
# Get current user
curl -s -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
  "$ATLASSIAN_INSTANCE_URL/rest/api/3/myself" | jq -r '.accountId'

# Save account ID for later
ACCOUNT_ID=$(curl -s -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
  "$ATLASSIAN_INSTANCE_URL/rest/api/3/myself" | jq -r '.accountId')
```

#### Step 4.2: List Epics and Get User Selection

**⚠️ MANDATORY PAUSE POINT**

```bash
# List active epics (exclude Done/Accepted)
curl -s -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
  "$ATLASSIAN_INSTANCE_URL/rest/api/3/search" \
  -G --data-urlencode 'jql=project=DS AND issuetype=Epic AND status NOT IN (Done,Accepted) ORDER BY updated DESC' \
  --data-urlencode 'fields=summary,status' | \
  jq -r '.issues[] | "\(.key): \(.fields.summary) [\(.fields.status.name)]"'
```

**Display results in table format:**
```
Active Epics in DS Project:

| Key | Summary | Status |
|-----|---------|--------|
| DS-9960 | CXShop Description Generation | In Progress |
| DS-9732 | Vera Chatbot Evaluation | In Progress |
...

Suggested: DS-9960 (most recently updated)
Hint: DLH-prefixed epics are related to data lake house

Which epic would you like to link this task to? (Enter epic key, e.g., DS-9960)
```

**STOP HERE and wait for user response.** DO NOT proceed until user confirms epic selection.

#### Step 4.3: List Features Under Selected Epic

**⚠️ MANDATORY PAUSE POINT**

After user selects epic (e.g., DS-9960):

```bash
# List active features under the epic
curl -s -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
  "$ATLASSIAN_INSTANCE_URL/rest/api/3/search" \
  -G --data-urlencode 'jql=project=DS AND issuetype=Feature AND "Epic Link"=DS-9960 AND status NOT IN (Done,Accepted) ORDER BY updated DESC' \
  --data-urlencode 'fields=summary,status' | \
  jq -r '.issues[] | "\(.key): \(.fields.summary) [\(.fields.status.name)]"'
```

**Display results:**
```
Active Features under DS-9960:

| Key | Summary | Status |
|-----|---------|--------|
| DS-9600 | Feature Name 1 | In Progress |
| DS-9601 | Feature Name 2 | Backlog |
...

Suggested: DS-9600 (most recently updated)

Which feature would you like to link this task to? (Enter feature key, e.g., DS-9600, or type 'skip' to skip)
```

**STOP HERE and wait for user response.** DO NOT proceed until user confirms feature selection or skips.

#### Step 4.4: Confirm and Create Task

After both epic and feature selections, show summary:

```
I will create 1 task in DS project:
- Summary: [Plan Title]
- Assignee: You (${ACCOUNT_ID})
- Epic Link: DS-9960
- Feature Link: DS-9600 (manual linking required)
- Description: Full plan details + repo URL

Proceed? (yes/no)
```

Wait for confirmation, then create:

```bash
# Create task with epic link
curl -s -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
  -X POST \
  -H "Content-Type: application/json" \
  -d '{
    "fields": {
      "project": {"key": "DS"},
      "summary": "[Plan Title]",
      "description": {
        "type": "doc",
        "version": 1,
        "content": [
          {
            "type": "paragraph",
            "content": [{"type": "text", "text": "[Full plan markdown]\n\nRepository: https://github.com/OWNER/REPO"}]
          }
        ]
      },
      "issuetype": {"id": "10001"},
      "assignee": {"accountId": "'$ACCOUNT_ID'"},
      "parent": {"key": "DS-9960"}
    }
  }' \
  "$ATLASSIAN_INSTANCE_URL/rest/api/3/issue" | jq -r '.key'
```

#### Step 4.5: Manual Feature Linking Instructions

Since Jira API doesn't support feature linking via `issuelinks` in `additional_fields`, provide instructions:

```
✅ Created Task: DS-1234
🔗 View: https://your-instance.atlassian.net/browse/DS-1234

⚠️ Manual Step Required:
To link this task to Feature DS-9600:
1. Open the task: https://your-instance.atlassian.net/browse/DS-1234
2. Click "Link issue"
3. Select: "is the story of (feature)"
4. Enter: DS-9600
5. Click "Link"
```

### Phase 5: Create Branch

After Jira task creation, create development branch:

```bash
# Get the task ID (e.g., DS-1234)
TASK_ID="DS-1234"

# Create branch from dev
gh api repos/OWNER/REPO/git/refs \
  -f ref="refs/heads/dev_${TASK_ID}" \
  -f sha="$(gh api repos/OWNER/REPO/git/ref/heads/dev | jq -r '.object.sha')"

# Verify branch created
gh api repos/OWNER/REPO/git/ref/heads/dev_${TASK_ID}
```

Confirm to user:
```
✅ Created branch: dev_DS-1234
🌿 Branch URL: https://github.com/OWNER/REPO/tree/dev_DS-1234

Next steps:
- Implement the plan on branch dev_DS-1234
- Create PR when ready
- Link PR to Jira task DS-1234
```

## Plan Style Guide

### Structure
- Clear, actionable steps
- Specific file paths and locations
- Expected outcomes for each step
- Technical details and dependencies

### Conciseness
- Focus on WHAT to do, not HOW (implementation decides HOW)
- Include context that can't be inferred
- Omit obvious details

### Format
Use markdown with:
- Headers for sections
- Numbered lists for sequential steps
- Bullet points for parallel tasks
- Code blocks for specific values/configs

### Example Good Plan

```markdown
# Add User Authentication

## Overview
Implement JWT-based authentication for the API

## Steps
1. **Create Auth Module**
   - New file: `src/auth/jwt.ts`
   - Implement: `generateToken()`, `verifyToken()`
   - Dependencies: `jsonwebtoken`, `bcrypt`

2. **Add Auth Middleware**
   - New file: `src/middleware/auth.ts`
   - Validate JWT from Authorization header
   - Attach user to request object

3. **Protect Routes**
   - Update: `src/routes/api.ts`
   - Apply middleware to protected endpoints
   - Maintain public routes: /login, /signup

4. **Add Tests**
   - New file: `tests/auth.test.ts`
   - Test token generation/validation
   - Test protected route access

## Technical Details
- JWT secret from environment variable
- Token expiry: 24 hours
- Password hashing: bcrypt with 10 rounds

## Success Criteria
- Users can login and receive valid JWT
- Protected routes reject invalid tokens
- All tests pass

## Repository
https://github.com/company/api-server
```

## Common Pitfalls to Avoid

1. **Skipping Confirmation Gates**: Always pause at Step 4.2 and 4.3
2. **Assuming Epic/Feature**: Never assume - always list and confirm
3. **Starting Implementation**: You are PLANNING ONLY
4. **Incomplete Context**: Use spawn for thorough research
5. **Vague Steps**: Be specific about files and actions
6. **Missing Repository URL**: Always include in Jira description

## Error Handling

**Repository Access Failed:**
- Verify repository name format: OWNER/REPO
- Check GITHUB_TOKEN is set
- Confirm user has repo access

**Jira API Failed:**
- Verify ATLASSIAN_* environment variables
- Check user has DS project access
- Validate epic/feature keys exist

**Branch Creation Failed:**
- Verify dev branch exists
- Check user has push permission
- Ensure branch name doesn't already exist

## Tips

1. Use spawn tool for large codebases (saves tokens)
2. Read .instructions.md files for project conventions
3. Check existing similar features for patterns
4. Include both happy path and edge cases in plans
5. Link related Jira issues if relevant
6. Tag plans with appropriate labels
7. DLH-prefixed epics relate to data lake house projects
