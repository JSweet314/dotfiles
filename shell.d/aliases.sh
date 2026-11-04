if [ "$(uname)" = "Darwin" ]; then
    alias ls="ls -lFshG"
else
    alias ls="ls -lFsh --color=auto"
fi
alias ga="git add"
alias gb="git branch"
alias gs="git status"
alias gc="git checkout"
alias gcam="git commit -m"
alias gcamai='git commit -m "$(commit-msg)"'
alias gcamaib='git commit -m "$(commit-msg --with-body)"'
alias gpom="git pull origin main"
alias gpod="git pull origin develop"
alias gprom="git pull --rebase origin main"
alias gpoh="git push origin HEAD"
alias gpohf="git push origin HEAD --force-with-lease"
alias gl="git log --graph --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold cyan)%aD%C(reset) %C(bold green)(%ar)%C(reset)%C(auto)%d%C(reset)%n''          %C(white)%s%C(reset) %C(dim white)- %an%C(reset)'"
alias grep="grep --color=auto"
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias gocode="cd ~/repos/github"
alias today="date -I"
alias vim=nvim
alias vi=nvim

# Remove formatting from text in the clipboard (macOS only).
if [ "$(uname)" = "Darwin" ]; then
    alias clipclean="pbpaste | pbcopy"
fi

alias serve="python3 -m http.server 3000"

# Use the shared ignore file with 'ag'.
alias ag='ag --path-to-ignore ~/.ignore'

# Open vim/bash without loading any config.
alias vimnilla='vi -u NONE'
alias bashnilla='bash --noprofile --norc'
