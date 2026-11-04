default: help

.PHONY: help
help: # Show help for each of the Makefile recipes.
	@grep -E '^[a-zA-Z0-9 -]+:.*#'  Makefile | sort | while read -r l; do printf "\033[1;32m$$(echo $$l | cut -f 1 -d':')\033[00m:$$(echo $$l | cut -f 2- -d'#')\n"; done

.PHONY: link
link: # Creates symbolic links.
	ln -sfn ${PWD}/shell.sh ~/.shell.sh
	ln -sfn ${PWD}/shell.d ~/.shell.d
	ln -sfn ${PWD}/shell.functions.d ~/.shell.functions.d
	ln -sfn ${PWD}/shell.private.d ~/.shell.private.d
	ln -sfn ${PWD}/zsh/zshrc ~/.zshrc
	ln -sfn ${PWD}/vim/vimrc ~/.vimrc
	mkdir -p ~/.vim ~/.config/nvim
	ln -sfn ${PWD}/vim/coc-settings.json ~/.vim/coc-settings.json
	ln -sfn ${PWD}/vim/coc-settings.json ~/.config/nvim/coc-settings.json
	ln -sfn ${PWD}/tmux/tmux.conf ~/.tmux.conf
	@if [ "$$(uname)" = "Linux" ]; then \
		mkdir -p ~/.config/systemd/user; \
		ln -sfn ${PWD}/tmux/tmux.service ~/.config/systemd/user/tmux.service; \
	fi
	ln -sfn ${PWD}/ag/ignore ~/.ignore
	@if [ "$$(uname)" = "Darwin" ]; then \
		mkdir -p ~/Library/Application\ Support/Code/User; \
		ln -sfn ${PWD}/vscode/settings.json ~/Library/Application\ Support/Code/User/settings.json; \
	fi
	mkdir -p ~/.claude/hooks
	ln -sfn ${PWD}/.claude/CLAUDE.md ~/.claude/CLAUDE.md
	ln -sfn ${PWD}/claude/settings.json ~/.claude/settings.json
	ln -sfn ${PWD}/claude/statusline.sh ~/.claude/statusline.sh
	ln -sfn ${PWD}/claude/hooks/tmux-notify.sh ~/.claude/hooks/tmux-notify.sh

.PHONY: iterm-profiles
iterm-profiles: # Install iTerm2 dynamic profiles (macOS).
	@mkdir -p ~/Library/Application\ Support/iTerm2/DynamicProfiles
	@jq -s '{"Profiles": .}' terminal/iTerm2/*.json > ~/Library/Application\ Support/iTerm2/DynamicProfiles/dotfiles.json
	@echo "Installed $$(jq '.Profiles | length' ~/Library/Application\ Support/iTerm2/DynamicProfiles/dotfiles.json) profiles"

.PHONY: install-binaries
install-binaries: # Install dotfiles binaries to /usr/local/bin.
	./scripts/install-binaries.sh

.PHONY: setup
setup: # Setup the local machine.
	./setup.sh

.PHONY: test-shell.d
test-shell.d: # Test and time the shell configuration file.
	./scripts/test-shell.d.sh
