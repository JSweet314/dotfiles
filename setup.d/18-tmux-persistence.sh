# Setup tmux session persistence via systemd (WSL/Linux with systemd only).
if [[ "$os" == "ubuntu" ]] && command -v systemctl >/dev/null 2>&1; then
    if ask "$os: Setup tmux session persistence (systemd service + resurrect)?" Y; then
        echo "$os: Enabling loginctl linger for $USER..."
        sudo loginctl enable-linger "$USER"

        mkdir -p "$HOME/.config/systemd/user"
        ensure_symlink "$(pwd)/tmux/tmux.service" "$HOME/.config/systemd/user/tmux.service"
        chmod +x "$(pwd)/tmux/tmux-save.sh"

        systemctl --user daemon-reload
        systemctl --user enable tmux.service
        echo "$os: tmux.service enabled. It will start on next login."
        echo "$os: To start now: systemctl --user start tmux.service"
    fi
fi
