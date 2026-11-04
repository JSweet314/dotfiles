# shell.sh
#
# Setup shell enviroment suitable for Bash and Zsh.
# This file should be sourced at the end of ~/.bashrc or ~/.zshrc

# If we are not running interactively do not continue loading this file.
case $- in *i*) ;; *) return ;; esac

# Set our preferred editor (both visual and line mode to be safe).
export EDITOR="vi"
export VISUAL="vi"

# Setup the path. Add local bin folders.
export PATH="$HOME/.local/bin:/usr/local/bin:/usr/local/sbin:$PATH"

# Set the local shell.
# Not good as it is not respecting what we use in setup.sh but still need a way
# to make this work (or fix the symlink issue).
if [ -e "/usr/local/bin/bash" ]; then
    export SHELL="/usr/local/bin/bash"
fi

# Set shell options based on shell type.
# Bash uses shopt, Zsh uses setopt with different option names.
if [ -n "$BASH_VERSION" ]; then
    shopt -s autocd cdspell dirspell cdable_vars 2>/dev/null
elif [ -n "$ZSH_VERSION" ]; then
    setopt AUTO_CD CORRECT 2>/dev/null
fi

# Uncomment the below if you want to be able to 'cd' into directories that are
# not just relative to the current location. For example, if the below was
# uncommented we could 'cd my_project' from anywhere if 'my_project' is in
# the 'repos' folder.
# CDPATH="~:~/repos"

# Configure the history to make it large and support multi-line commands.
if [ -n "$BASH_VERSION" ]; then
    shopt -s histappend cmdhist 2>/dev/null
    PROMPT_COMMAND='history -a'
    HISTSIZE=10000
    HISTFILESIZE=100000
elif [ -n "$ZSH_VERSION" ]; then
    setopt INC_APPEND_HISTORY HIST_IGNORE_DUPS 2>/dev/null
    HISTSIZE=10000
    SAVEHIST=100000
fi

# Add support to the terminal for colours.
#   See: https://github.com/nathanbuchar/atom-one-dark-terminal
export CLICOLOR=1
export LSCOLORS=ExFxBxDxCxegedabagacad

# We're an xterm 256bit colour terminal, just in case anyone asks...
export TERM="xterm-256color"
alias tmux="tmux -2"

case "${COLORTERM:-}" in
    gnome-*)
        if [ "$TERM" = "xterm" ] && infocmp gnome-256color >/dev/null 2>&1; then
            export TERM=gnome-256color
        fi
        ;;
esac
if infocmp xterm-256color >/dev/null 2>&1; then export TERM=xterm-256color; fi

# Set the language. This is required for some Python tools.
# Fix 'perl: warning: Setting locale failed.'
# export LC_ALL=en_US.UTF-8
# export LANG=en_US.UTF-8

# Start tmux - as long as it is not already started and as long as we are not in
# a vscode terminal. By this point in the script we know we are in an
# interactive shell.
# https://askubuntu.com/questions/1021553/can-i-check-if-the-terminal-was-started-by-visual-studio-code
# Similar for Android:
# https://youtrack.jetbrains.com/articles/IDEA-A-19/Shell-Environment-Loading
TMUX_NO_EXEC=1
if command -v tmux >/dev/null 2>&1; then
    IS_IN_IDE=0
    if [ "$TERM_PROGRAM" = "vscode" ] || [ -n "$INTELLIJ_ENVIRONMENT_READER" ]; then
        IS_IN_IDE=1
    fi
    if [ "${IS_IN_IDE}" != "1" ]; then
        # We *are* interactive, and we are not in an IDE, so if we are not already
        # in tmux, start it.
        # TMUX_NO_EXEC=1 disables exec behavior (allows detaching to shell)
        if [ -z "$TMUX" ]; then
            # Run tmux as a systemd user service so sessions survive closing
            # the WSL terminal. Skipped where systemd or the unit is missing
            # (macOS, fresh Linux).
            if command -v systemctl >/dev/null 2>&1 \
                && systemctl --user cat tmux.service &>/dev/null; then
                systemctl --user start tmux.service 2>/dev/null
                tmux attach || tmux new-session
            elif [ "$TMUX_NO_EXEC" = "1" ]; then
                tmux attach || tmux new-session
            else
                tmux attach || exec tmux new-session && exit
            fi
        fi
    fi
fi

# Load auto-completions depending on our shell.
if [ -n "$BASH_VERSION" ]; then
    # Source auto-completions from the Mac and Linux locations.
    # Note that this is based on Bash Completion 2, which requires Bash 4 or onwards.
    [[ -f /etc/bash_completion ]] && . /etc/bash_completion
fi

# Import all shell functions and shell.d files.
for file in $HOME/.shell.functions.d/*; do
    [ -e "$file" ] || continue
    source "$file"
done
for file in $HOME/.shell.d/*; do
    [ -e "$file" ] || continue
    source "$file"
done

# Import everything from the .shell.private.d folder.
if [ -d $HOME/.shell.private.d ]; then
    for file in $HOME/.shell.private.d/*; do
        [ -e "$file" ] || continue
        source "$file"
    done
fi

# If we have a .private folder, source everything in it. This is useful for
# automatically loading things like project specific secrets.
if [ -d "$HOME/.shell-private.d" ]; then
    for private in $HOME/.shell-private.d/*; do
        [ -e "$private" ] || continue
        source "$private"
    done
fi

# Set my preferred prompt.
set_ps1 "sweet" || true

# vim/vimrc shells out to clip.exe for the WSL clipboard, so it must be on PATH.
# The directory check keeps this a no-op outside WSL.
if [ -d "/mnt/c/Windows/System32" ]; then
    export PATH="$PATH:/mnt/c/Windows/System32"
fi
