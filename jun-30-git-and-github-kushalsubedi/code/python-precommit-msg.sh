#!/bin/sh

COMMIT_MSG_FILE=$1
COMMIT_MSG=$(cat "$COMMIT_MSG_FILE")

CONVENTIONAL_REGEX="^(feat|fix|docs|style|refactor|perf|test|chore|ci|build|revert)(\([a-z0-9\-]+\))?: .{1,}"

echo "🔍 [commit-msg] Checking commit message format..."

if echo "$COMMIT_MSG" | grep -qE "$CONVENTIONAL_REGEX"; then
  echo "✅ [commit-msg] Commit message is properly formatted."
else
  echo ""
  echo "❌ [commit-msg] Improper commit message format!"
  echo "   Your message: \"$COMMIT_MSG\""
  echo ""
  echo "🔧 Expected format: <type>(<scope>): <description>"
  echo "   Example: feat(auth): add login endpoint"
  echo ""
  echo "   Allowed types: feat, fix, docs, style, refactor, perf, test, chore, ci, build, revert"
  exit 1
fi
