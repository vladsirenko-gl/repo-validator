# Git Update Notifier

A system to monitor multiple Git repositories for updates and provide interactive update management on macOS.

## Overview

This tool automatically checks multiple Git repositories for new commits and maintains a list of repositories with pending updates. It's designed to run as a background service using macOS launchd and provides an interactive script to selectively update repositories.

## Components

### Scripts
- **`check_git_updates.sh`** - Main monitoring script that checks repositories for updates
- **`run_git_updates`** - Interactive script to selectively update repositories with pending changes

### Configuration Files
- **`repos.txt`** - List of repository paths to monitor (one per line)
- **`com.user.gitupdates.plist`** - launchd configuration for automatic scheduling
- **`updates_pending.txt`** - Generated file listing repositories with pending updates (git-ignored)

## How It Works

1. **Background Monitoring**: The launchd service runs `check_git_updates.sh` hourly
2. **Update Detection**: The script fetches latest changes and compares local vs remote commits
3. **Pending Updates**: Repositories needing updates are written to `updates_pending.txt`
4. **Interactive Updates**: Run `run_git_updates` to selectively update repositories

## Setup

### 1. Configure Repositories
Add repository paths to `repos.txt`, one per line:
```
/Users/username/project1
/Users/username/project2
~/code/my-repo
```

### 2. Make Scripts Executable
```bash
chmod +x check_git_updates.sh run_git_updates
```

### 3. Update Script Path (if needed)
Edit `com.user.gitupdates.plist` to ensure the script path matches your installation:
```xml
<string>/Users/vlad/code/repo-validator/check_git_updates.sh</string>
```

### 4. Install launchd Service
```bash
# Copy plist to LaunchAgents directory
cp com.user.gitupdates.plist ~/Library/LaunchAgents/

# Load the service
launchctl load ~/Library/LaunchAgents/com.user.gitupdates.plist
```

## Usage

### Automatic Monitoring
Once the launchd service is loaded, it will automatically check for updates every hour.

### Manual Check
```bash
./check_git_updates.sh
```

### Interactive Updates
```bash
./run_git_updates
```

This will present a menu to:
- Update individual repositories
- Update all repositories at once
- Exit without updating

### View Logs
Check launchd service logs:
```bash
tail -f /tmp/com.user.gitupdates.stdout.log
tail -f /tmp/com.user.gitupdates.stderr.log
```

## Integration with Starship Prompt

This system can integrate with the [Starship prompt](https://starship.rs/) to show a visual indicator when updates are pending. The presence of `updates_pending.txt` with content can trigger custom prompt segments.

## Uninstalling

To stop and remove the service:
```bash
launchctl unload ~/Library/LaunchAgents/com.user.gitupdates.plist
rm ~/Library/LaunchAgents/com.user.gitupdates.plist
```

## Requirements

- macOS (for launchd integration)
- Git command line tools
- Bash shell

## File Structure

```
repo-validator/
├── check_git_updates.sh    # Main monitoring script
├── run_git_updates         # Interactive update script
├── repos.txt              # Repository list configuration
├── com.user.gitupdates.plist # launchd service configuration
├── updates_pending.txt    # Generated pending updates list (git-ignored)
├── .gitignore            # Git ignore rules
└── README.md             # This file
```

## Troubleshooting

- **Service not running**: Check if plist is loaded with `launchctl list | grep gitupdates`
- **No updates detected**: Verify repository paths in `repos.txt` and ensure they're valid Git repositories
- **Permission issues**: Ensure scripts are executable and paths are accessible
- **Check logs**: Review stdout/stderr logs in `/tmp/` for error messages
