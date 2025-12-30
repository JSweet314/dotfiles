#!/bin/bash

set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <organization-name>"
    echo "Example: $0 github"
    exit 1
fi

ORG="$1"

if ! command -v gh &> /dev/null; then
    echo "Error: GitHub CLI (gh) is not installed."
    echo "Install it from: https://cli.github.com/"
    exit 1
fi

if ! gh auth status &> /dev/null; then
    echo "Error: Not authenticated with GitHub CLI."
    echo "Run: gh auth login"
    exit 1
fi

# Following users requires the user:follow scope which isn't included by default
scopes=$(gh api user -H "Accept: application/vnd.github.v3+json" --jq '.X-OAuth-Scopes' 2>/dev/null || gh auth status --show-token 2>&1 | grep "Token scopes" | sed 's/.*Token scopes: //')
if [[ ! "$scopes" == *"user:follow"* ]]; then
    echo "Error: Missing 'user:follow' scope in GitHub token."
    echo "Please run: gh auth refresh -s user:follow"
    echo "Current scopes: $scopes"
    exit 1
fi

echo "Fetching members of organization: $ORG"

members=$(gh api "orgs/$ORG/members" --paginate --jq '.[].login')

if [ -z "$members" ]; then
    echo "No members found or unable to access organization: $ORG"
    exit 1
fi

member_count=$(echo "$members" | wc -l)
echo "Found $member_count members in $ORG"
echo

followed=0
skipped=0

for username in $members; do
    echo -n "Following @$username... "

    # Check first to avoid unnecessary API calls since PUT always succeeds
    set +e  # API calls return non-zero for expected conditions (e.g., not following)
    gh api "user/following/$username" --silent 2>/dev/null
    check_result=$?
    set -e

    if [ $check_result -eq 0 ]; then
        echo "already following"
        skipped=$((skipped + 1))
    else
        set +e
        gh api -X PUT "user/following/$username" --silent 2>/dev/null
        follow_result=$?
        set -e

        if [ $follow_result -eq 0 ]; then
            echo "✓"
            followed=$((followed + 1))
        else
            echo "failed"
        fi
    fi
done

echo
echo "Summary:"
echo "- Followed: $followed new users"
echo "- Skipped: $skipped (already following)"
echo "- Total members: $member_count"
