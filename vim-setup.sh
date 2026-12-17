#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_VIMRC="$REPO_DIR/.vimrc"
TARGET_VIMRC="$HOME/.vimrc"

if [ ! -f "$SOURCE_VIMRC" ]; then
    echo "Error: $SOURCE_VIMRC not found" >&2
    exit 1
fi

if ! command -v vim >/dev/null 2>&1; then
    echo "vim not found, installing..."
    if command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update
        sudo apt-get install -y vim
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y vim
    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -S --noconfirm vim
    elif command -v brew >/dev/null 2>&1; then
        brew install vim
    else
        echo "Error: could not detect a supported package manager. Install vim manually and re-run this script." >&2
        exit 1
    fi
fi

# vim-oscyank: copy yanks to the local clipboard over SSH (OSC 52)
OSCYANK_DIR="$HOME/.vim/pack/plugins/start/vim-oscyank"
if [ -d "$OSCYANK_DIR" ]; then
    echo "vim-oscyank already installed at $OSCYANK_DIR"
elif command -v git >/dev/null 2>&1; then
    echo "Installing vim-oscyank to $OSCYANK_DIR"
    mkdir -p "$(dirname "$OSCYANK_DIR")"
    git clone --depth 1 https://github.com/ojroques/vim-oscyank.git "$OSCYANK_DIR"
else
    echo "Warning: git not found, skipping vim-oscyank install (SSH clipboard copy won't work in Vim)." >&2
fi

if [ -e "$TARGET_VIMRC" ] || [ -L "$TARGET_VIMRC" ]; then
    if [ -L "$TARGET_VIMRC" ] && [ "$(readlink "$TARGET_VIMRC")" = "$SOURCE_VIMRC" ]; then
        echo "$TARGET_VIMRC already links to $SOURCE_VIMRC, nothing to do."
        exit 0
    fi
    BACKUP="$TARGET_VIMRC.bak.$(date +%Y%m%d%H%M%S)"
    echo "Backing up existing $TARGET_VIMRC to $BACKUP"
    mv "$TARGET_VIMRC" "$BACKUP"
fi

ln -s "$SOURCE_VIMRC" "$TARGET_VIMRC"
echo "Linked $TARGET_VIMRC -> $SOURCE_VIMRC"
