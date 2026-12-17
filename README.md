# my-env-setup

Personal Vim configuration.

## Install

```bash
git clone https://github.com/UsoNemophila/vim-setup.git
cd vim-setup
./vim-setup.sh
```

`vim-setup.sh`:
- installs `vim` if it isn't already present (supports apt, dnf, pacman, and Homebrew)
- installs the [vim-oscyank](https://github.com/ojroques/vim-oscyank) plugin to `~/.vim/pack/plugins/start/vim-oscyank` (skipped if already there; needs `git`)
- backs up any existing `~/.vimrc` (as `~/.vimrc.bak.<timestamp>`)
- symlinks this repo's `.vimrc` to `~/.vimrc`

Since it's a symlink, pulling future updates in this repo (`git pull`) updates `~/.vimrc` automatically — no need to re-run the script unless `~/.vimrc` was replaced by something else.

## What's configured

- **Display**: absolute + relative line numbers (`nu` / `rnu`), cursorline, ruler, dark background, bold brown/yellow line numbers
- **Editing**: `expandtab`, `autoindent`, `backspace=2`, mouse support (`mouse=a`)
- **Filetypes**: `filetype plugin indent on`, `syntax enable`; 2-space indent for HTML/CSS
- **Search**: incremental (`incsearch`), case-insensitive (`ignorecase`)
- **Clipboard**: `clipboard=unnamedplus,unnamed` — yank/paste use the system clipboard; over SSH, yanks are sent to your local clipboard via OSC 52 (see below)
- **Auto-pairs**: auto-closing `()`, `{}`, `[]`, `"`, `'`; typing a closing char over an existing one just moves past it; `<CR>` between `{}` opens an indented block

## Copy to clipboard over SSH (OSC 52)

When you yank (`y`) in Vim on a remote machine, the text is copied to the clipboard of the computer you're SSH-ing **from**, using the OSC 52 terminal escape sequence. Your terminal must support OSC 52 (e.g. Windows Terminal, iTerm2, WezTerm, kitty, Alacritty; tmux needs `set -g set-clipboard on`).

- **Neovim (0.10+)**: works out of the box — when `$SSH_TTY` is set, the built-in `vim.ui.clipboard.osc52` provider is used for the `+` / `*` registers. Pasting uses the unnamed register (OSC 52 paste is not requested from the terminal).
- **Vim**: requires the [vim-oscyank](https://github.com/ojroques/vim-oscyank) plugin. Every plain `y` into the unnamed register is then forwarded with `:OSCYankRegister`. `vim-setup.sh` installs it automatically; to install it by hand:

  ```bash
  git clone https://github.com/ojroques/vim-oscyank.git ~/.vim/pack/plugins/start/vim-oscyank
  ```

  Without the plugin the autocmd is skipped silently, so the config still loads fine.

## Full `.vimrc`

```vim
" ---------------Custom---------------
" File Types & Syntax Highlighting
filetype on
filetype plugin on
filetype indent on
" language zh_TW.UTF-8
syntax enable
set nocompatible
" Relative line number
set nu
set rnu
" set ts=4
set expandtab
set autoindent
" set shiftwidth=4
" set nobackup
set ruler
set bg=dark
set mouse=a
set cursorline
set backspace=2
" Search Settings
set incsearch
set ignorecase
highlight LineNr cterm=bold ctermfg=brown ctermbg=NONE
highlight CursorLineNr cterm=bold ctermfg=Yellow ctermbg=NONE
au FileType html,css set shiftwidth=2

" ---- Clipboard over SSH (OSC 52) ----
set clipboard=unnamedplus,unnamed
if has('nvim')
  if !empty($SSH_TTY)
lua << EOF
  local osc52 = require('vim.ui.clipboard.osc52')
  local function paste()
    return { vim.fn.split(vim.fn.getreg(''), '\n'), vim.fn.getregtype('') }
  end
  vim.g.clipboard = {
    name = 'OSC 52',
    copy  = { ['+'] = osc52.copy('+'), ['*'] = osc52.copy('*') },
    paste = { ['+'] = paste, ['*'] = paste },
  }
EOF
  endif
else
  augroup OSCYank
    autocmd!
    autocmd TextYankPost *
        \ if exists(':OSCYankRegister') && v:event.operator is 'y' && v:event.regname is '' |
        \ execute 'OSCYankRegister "' |
        \ endif
  augroup END
endif

:inoremap ( ()<LEFT>
:inoremap ) <c-r>=ClosePair(')')<CR>
:inoremap { {}<LEFT>
:inoremap } <c-r>=ClosePair('}')<CR>
:inoremap [ []<LEFT>
:inoremap ] <c-r>=ClosePair(']')<CR>
:inoremap " <c-r>=Quote('"')<CR>
:inoremap ' <c-r>=Quote("'")<CR>
:inoremap <CR> <c-r>=OpenBracket('}')<CR>
function! ClosePair(char)
    if getline('.')[col('.') - 1] == a:char
		        return "\<Right>"
	else
			    return a:char
	endif
endfunction

function! Quote(char)
    if getline('.')[col('.') - 1] == a:char
		        return "\<Right>"
	else
			    return a:char . a:char . "\<Left>"
	endif
endfunction

function! OpenBracket(char)
    if getline('.')[col('.') - 1] == a:char
        return "\<CR>\<ESC>\O"
    else
        return "\<CR>"
    endif
endfunction
```
