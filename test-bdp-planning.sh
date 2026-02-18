#!/bin/bash

# Test BDP Planning Skill
# This script tests the full planning workflow

echo "=== Testing BDP Planning Skill ==="
echo ""

# Initial message with the bug report - tell the agent to clone the repo first
docker compose run --rm nanobot agent -m "I want to create an implementation plan to fix a bug in https://github.com/cathay-pacific-airways/biccdlh-platform-minibatch-common-modules-cdk. The bug is: The logic used to determine the delta in the sor_delta tables (and indirectly the sor_hist tables) is not populating the sys_last_upd_timestamp & source_filename values as expected. The records which have been deleted (indicated by sys_update_strategy = 'D') do not have a source_filename associated with it and copy the sys_last_upd_timestamp value from the original insert. The logic for populating the sor_delta & sor_hist tables can be found in glue/ingestion/sor.py. Please clone the repo, analyze the code, create a detailed implementation plan, and then ask me if I want to save it to Jira."

echo ""
echo "=== Test Complete ==="
