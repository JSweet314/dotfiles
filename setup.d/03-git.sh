# Configure Git.
if [[ "$os" == "osx" ]]; then
    echo "$os: Installing git..."
    brew install git

    echo "$os: Installing gpg..."
    # Install GPG and Pinentry for Mac.
    brew install gnupg pinentry-mac

    # Tell GPG to use pinentry-mac, and restart the agent. Create the gnupg
    # folder if we have to.
    mkdir -p ~/.gnupg
    echo "pinentry-program $(brew --prefix)/bin/pinentry-mac" >> ~/.gnupg/gpg-agent.conf
    gpgconf --kill gpg-agent

    # Make sure we lock down the gpg config folder.
    # Set ownership to your own user and primary group.
    chown -R "$USER:$(id -gn)" ~/.gnupg
    # Set permissions to read, write, execute for only yourself, no others.
    chmod 700 ~/.gnupg
    # Set permissions to read, write for only yourself, no others.
    chmod 600 ~/.gnupg/*

elif [[ "$os" == "ubuntu" ]]; then
    echo "$os: Installing git..."
    sudo apt install -y git

    echo "$os: Installing gpg..."
    sudo apt install -y gnupg2
fi

# Configure Git user.
if ask "$os: Configure git user (name and email)?" Y; then
    read -p "Enter your git user name: " git_name
    read -p "Enter your git email: " git_email
    git config --global user.name "$git_name"
    git config --global user.email "$git_email"
fi

# Configure GPG signing.
if ask "$os: Enable GPG commit signing?" N; then
    read -p "Enter your GPG signing key ID (leave blank to skip): " gpg_key
    if [[ -n "$gpg_key" ]]; then
        git config --global user.signingKey "$gpg_key"
    fi
    git config --global commit.gpgSign true
    git config --global tag.forceSignAnnotated true
    git config --global gpg.program "gpg"
    # Note: on ubuntu we might need gpg2
fi
