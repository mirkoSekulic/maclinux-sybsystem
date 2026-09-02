#!/bin/bash

# Ensure bash_history file exists
touch /mnt/local/.bash_history

# Create symlink for bash_history if it doesn't exist
if [ ! -L "$HOME/.bash_history" ]; then
    ln -s /mnt/local/.bash_history "$HOME/.bash_history"
fi

# Ensure gitconfig file exists
touch /mnt/local/.gitconfig

# Create symlink for gitconfig if it doesn't exist
if [ ! -L "$HOME/.gitconfig" ]; then
    ln -s /mnt/local/.gitconfig "$HOME/.gitconfig"
fi

# Ensure personal aliases file exists
touch /mnt/local/.bash_aliases_ignored

# Create symlink for personal aliases if it doesn't exist
if [ ! -e "$HOME/.bash_aliases_ignored" ] && [ ! -L "$HOME/.bash_aliases_ignored" ]; then
    ln -s /mnt/local/.bash_aliases_ignored "$HOME/.bash_aliases_ignored"
fi

# Start bash (it will automatically source .bashrc)
exec bash
