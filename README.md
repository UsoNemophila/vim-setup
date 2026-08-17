# my-env-setup

Personal Vim configuration.

## Install

```bash
git clone https://github.com/nighteraser/my-env-setup.git
cd my-env-setup
./vim-setup.sh
```

`vim-setup.sh`:
- installs `vim` if it isn't already present (supports apt, dnf, pacman, and Homebrew)
- backs up any existing `~/.vimrc` (as `~/.vimrc.bak.<timestamp>`)
- symlinks this repo's `.vimrc` to `~/.vimrc`

Since it's a symlink, pulling future updates in this repo (`git pull`) updates `~/.vimrc` automatically — no need to re-run the script unless `~/.vimrc` was replaced by something else.

## What's configured

- Relative + absolute line numbers, cursorline, ruler, mouse support
- System clipboard integration (`unnamedplus`/`unnamed`/`autoselect`)
- Sane defaults: `expandtab`, `autoindent`, incremental/case-insensitive search
- 2-space indent for HTML/CSS files
- Auto-closing `()`, `{}`, `[]`, `"`, `'`, plus smart-`<CR>` expansion inside brackets
