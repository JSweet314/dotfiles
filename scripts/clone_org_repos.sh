#!/bin/bash

# GitHub organization cloning script using GitHub CLI
# Usage: ./clone_org_repos.sh <org_name>

set -e

# Check if organization name is provided
if [ $# -lt 1 ]; then
    echo "Usage: $0 <org_name>"
    echo "Example: $0 myorganization"
    exit 1
fi

ORG_NAME="$1"

# Check if gh CLI is installed
if ! command -v gh &> /dev/null; then
    echo "Error: GitHub CLI (gh) is not installed"
    echo "Install it from: https://cli.github.com/"
    exit 1
fi

# Check if user is authenticated
if ! gh auth status &> /dev/null; then
    echo "Error: Not authenticated with GitHub CLI"
    echo "Run: gh auth login"
    exit 1
fi

# Create directory for the organization if it doesn't exist
if [ ! -d "$ORG_NAME" ]; then
    mkdir -p "$ORG_NAME"
fi

cd "$ORG_NAME"

echo "Fetching repositories for organization: $ORG_NAME..."

# Get all repository names from the organization
# Use --limit to get all repos (default is 30)
repos=$(gh repo list "$ORG_NAME" --limit 1000 --json name,nameWithOwner --jq '.[].nameWithOwner')

# Check if any repos were found
if [ -z "$repos" ]; then
    echo "No repositories found for organization: $ORG_NAME"
    echo "Make sure you have access to this organization"
    exit 1
fi

# Count total repos
total=$(echo "$repos" | wc -l)
echo "Found $total repositories"
echo ""

# Clone each repository
count=0
echo "$repos" | while read -r repo; do
    if [ -n "$repo" ]; then
        count=$((count + 1))
        repo_name=$(basename "$repo")

        echo "[$count/$total] Processing $repo_name..."

        if [ -d "$repo_name" ]; then
            echo "  → Repository already exists, pulling latest changes..."
            cd "$repo_name"
            git pull
            cd ..
        else
            echo "  → Cloning $repo_name..."
            gh repo clone "$repo" -- --recurse-submodules
        fi
    fi
done

echo ""
echo "✓ Finished cloning all repositories for $ORG_NAME"
echo "Repositories are in: $(pwd)"