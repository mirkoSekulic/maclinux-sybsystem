# Local Files

This directory contains local configuration files that are gitignored.

## .bash_aliases_ignored (gitignored)

This file is created automatically and symlinked to
`/home/ubuntu/.bash_aliases_ignored` inside the container. Add personal Bash
aliases here when they should not be committed to Git.

Example:
```bash
# Add your personal aliases
echo "alias myalias='echo hello'" >> mnt/local/.bash_aliases_ignored
```

## .bash_history (gitignored)

This file is automatically created on first container run and stores your bash command history. It persists across container restarts, so you won't lose your command history when recreating the container.

## .gitconfig (gitignored)

This file is automatically created on first container run and stores your git configuration. Any git settings you configure using `git config --global` inside the container will be saved here and persist across container restarts.
