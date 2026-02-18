#!/bin/bash
# Test Jira API calls directly
# Load environment variables from .env
set -a
source .env 2>/dev/null || echo "Warning: .env not found"
set +a

echo "=== Testing Jira API ==="
echo ""

echo "1. Testing authentication..."
ACCOUNT_ID=$(curl -s -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
  "$ATLASSIAN_INSTANCE_URL/rest/api/3/myself" | jq -r '.accountId')
echo "Account ID: $ACCOUNT_ID"
echo ""

echo "2. Listing epics..."
curl -s -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
  "$ATLASSIAN_INSTANCE_URL/rest/api/3/search" \
  -G --data-urlencode 'jql=project=DS AND issuetype=Epic AND status NOT IN (Done,Accepted) ORDER BY updated DESC' \
  --data-urlencode 'fields=summary,status' \
  --data-urlencode 'maxResults=5' | jq -r '.issues[] | "\(.key): \(.fields.summary) [\(.fields.status.name)]"'
echo ""

echo "3. Test complete!"
