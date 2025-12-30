#!/usr/bin/bash

# setup keychain to remember ssh passphrase for session.
eval `keychain --eval --agents ssh id_ed25519`
