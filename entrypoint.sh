#!/bin/bash

# Ensure bash_history file exists
touch /mnt/local/.bash_history

# Create symlink for bash_history if it doesn't exist
if [ ! -L /root/.bash_history ]; then
    ln -s /mnt/local/.bash_history /root/.bash_history
fi

# Ensure gitconfig file exists
touch /mnt/local/.gitconfig

# Create symlink for gitconfig if it doesn't exist
if [ ! -L /root/.gitconfig ]; then
    ln -s /mnt/local/.gitconfig /root/.gitconfig
fi

# Create symlink for bash_aliases_ignored if the file exists on host
if [ -f /mnt/local/.bash_aliases_ignored ] && [ ! -e /root/.bash_aliases_ignored ]; then
    ln -s /mnt/local/.bash_aliases_ignored /root/.bash_aliases_ignored
fi

# Start bash (it will automatically source .bashrc)
bash
