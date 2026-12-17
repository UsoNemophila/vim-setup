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
