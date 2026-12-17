# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository purpose

Personal Vim dotfiles repo. There is no build, lint, or test tooling — the repository just holds Vim configuration to be installed on a machine.

## Files

- `.vimrc` — the actual Vim configuration (line numbers, clipboard, search, indentation, auto-closing brackets/quotes via `ClosePair()`, `Quote()`, `OpenBracket()`).
- `vim-setup.sh` — installer. Installs `vim` if missing (apt/dnf/pacman/brew), clones the `vim-oscyank` plugin into `~/.vim/pack/plugins/start/` (used by the OSC 52 clipboard block in `.vimrc`), backs up any existing `~/.vimrc`, and symlinks this repo's `.vimrc` to `~/.vimrc`.
- `README.md` — install instructions for cloning this repo onto a new machine.

## Working in this repo

- Treat `.vimrc` as the source of truth for Vim settings; `~/.vimrc` is a symlink to it, so edits here take effect immediately on machines that ran `vim-setup.sh`.
- Changes here are config edits, not application code — verify by reading the Vimscript, since there is no test suite to run.
