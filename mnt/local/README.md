# Local Files

This directory contains local configuration files that are gitignored.

## .bash_aliases_ignored (gitignored)

Create this file if you want to add personal bash aliases that should not be committed to git. This file will be automatically symlinked to `/root/.bash_aliases_ignored` inside the container.

Example:
```bash
# Create the file
touch mnt/local/.bash_aliases_ignored

# Add your personal aliases
echo "alias myalias='echo hello'" >> mnt/local/.bash_aliases_ignored
```

## .bash_history (gitignored)

This file is automatically created on first container run and stores your bash command history. It persists across container restarts, so you won't lose your command history when recreating the container.

## .gitconfig (gitignored)

This file is automatically created on first container run and stores your git configuration. Any git settings you configure using `git config --global` inside the container will be saved here and persist across container restarts.
