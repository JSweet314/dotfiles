#!/usr/bin/env sh

# This script installs the dotfiles locally. Note that it should be run from the
# dotfiles folder so that the links are set properly!

# Create links for the shell configuration.
ln -sf "$PWD/shell.sh" "$HOME/.shell.sh"
ln -sf "$PWD/shell.d" "$HOME/.shell.d"
ln -sf "$PWD/shell.private.d" "$HOME/.shell.private.d"
ln -sf "$PWD/shell.functions.d" "$HOME/.shell.functions.d"

# Source our shell configuration in any local shell config files.

# If we don't have the 'source ~/.shell.d' line in our config, add it.
source_command="[ -r ~/.shell.sh ] && source ~/.shell.sh"
if ! grep -q "${source_command}" ~/.bashrc; then
  echo ".shell.sh is not sourced in '~/.bashrc' adding this now..."
  echo "${source_command}" >> ~/.bashrc
fi
