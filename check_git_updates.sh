#!/bin/bash

# The file where you list your repository paths
REPO_LIST_FILE="$HOME/code/repo-validator/repos.txt"
# The file where we'll store the list of outdated repos
PENDING_UPDATES_FILE="$HOME/code/repo-validator/updates_pending.txt"

# Ensure the repo list file exists
touch "$REPO_LIST_FILE"

# Clear the previous pending updates file
> "$PENDING_UPDATES_FILE"

# Check if the repo list file is empty
if [ ! -s "$REPO_LIST_FILE" ]; then
    # File is empty or doesn't exist, so we're done.
    # The empty updates_pending.txt file will cause the Starship icon to disappear.
    exit 0
fi

# Loop through each repository path in the list
while IFS= read -r repo_path || [[ -n "$repo_path" ]]; do
    # Expand tilde to home directory
    eval repo_path="$repo_path"

    if [ -d "$repo_path/.git" ]; then
        echo "Checking: $repo_path"
        cd "$repo_path" || continue

        # Fetch the latest updates from the remote without merging
        git fetch --quiet

        # Get the commit hashes for local and remote HEAD
        LOCAL=$(git rev-parse @)
        REMOTE=$(git rev-parse @{u})
        BASE=$(git merge-base @ @{u})

        if [ "$LOCAL" != "$REMOTE" ] && [ "$LOCAL" == "$BASE" ]; then
            # If local is not the same as remote, and local is an ancestor of remote,
            # it means we need to pull.
            echo " -> Update needed for $repo_path"
            echo "$repo_path" >> "$PENDING_UPDATES_FILE"
        fi

        # Return to the original directory
        cd - > /dev/null
    else
        echo "Warning: '$repo_path' is not a valid Git repository. Skipping."
    fi
done < "$REPO_LIST_FILE"

echo "Check complete."
