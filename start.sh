#!/bin/zsh
# Start n8n with its data stored in this folder (./.n8n)
cd "$(dirname "$0")" || exit 1
source ~/.nvm/nvm.sh
nvm use 24 || exit 1
N8N_USER_FOLDER="$PWD" N8N_LISTEN_ADDRESS=127.0.0.1 exec npx n8n
