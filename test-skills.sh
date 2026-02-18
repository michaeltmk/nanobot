#!/bin/bash
# Test script for GitHub, tmux, and summarize skills

set -e

echo "=== Testing GitHub, tmux, and summarize Skills in Docker ==="
echo ""

# Check if GITHUB_TOKEN is set
if [ -z "$GITHUB_TOKEN" ]; then
    echo "⚠️  GITHUB_TOKEN is not set. GitHub skill will have limited functionality."
    echo "   Set it with: export GITHUB_TOKEN=your_token_here"
    echo ""
fi

echo "1. Testing binary availability..."
docker compose run --rm --entrypoint sh nanobot -c "which gh && which tmux && which summarize && echo '---' && gh --version && tmux -V && summarize --version"
echo "✅ All binaries are installed"
echo ""

echo "2. Testing tmux skill..."
docker compose run --rm nanobot agent -m "create a tmux session named skill-test and list all sessions"
echo "✅ tmux skill works"
echo ""

if [ -n "$GITHUB_TOKEN" ]; then
    echo "3. Testing GitHub skill with authentication..."
    docker compose run --rm nanobot agent -m "use gh auth status to check GitHub authentication"
    echo "✅ GitHub skill with token works"
else
    echo "3. Skipping GitHub authentication test (no GITHUB_TOKEN set)"
fi
echo ""

echo "4. Testing summarize skill..."
docker compose run --rm nanobot agent -m "run: summarize --help | head -5"
echo "✅ summarize skill is available"
echo ""

echo "=== All tests completed ==="
echo ""
echo "To use these skills:"
echo "  - Set GITHUB_TOKEN: export GITHUB_TOKEN=your_token"
echo "  - Set API key for summarize: export GEMINI_API_KEY=your_key"
echo "  - Or create .env file with these variables"
echo "  - Run agent: docker compose run --rm nanobot agent -m 'your message'"
