runtime! defaults.vim

filetype indent off

set colorcolumn=80

syntax on

" Richer colors (24-bit)
if (has("termguicolors"))
    set termguicolors
endif

" Only do these changes if 256color is supported or if tmux is being used
if &term =~# '256color' || &term =~# 'tmux'
    " Get colors working in tmux
    let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
    let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
endif

" Colors/bkgnd
set background=dark
colorscheme torte

set ttimeoutlen=0

" No need for vi compat
set nocompatible

" Ignore case if search=nocaps; otherwise strict
set ignorecase
set smartcase

" Formatting
set tabstop=4
set shiftwidth=4
set softtabstop=4
set copyindent
set autoindent
set expandtab

set showcmd

" Unhighlight search terms if <esc><esc><ret>
nnoremap <silent> <esc><esc> :noh<cr>

" Show trailing whitespace in RED
highlight ExtraWhitespace ctermbg=LightYellow guibg=#666600
match ExtraWhitespace /\s\+$/
                                                           

" Remove whitespace if <leader><r><ret>
nnoremap <leader>r :%s/\s\+$//e<cr>

" Allow up to 1k lines to be saved in internal vim buffer
set viminfo='100,<1000,s10,h

" Shows char/line number in bottom right
set ruler

" Set up search highlighting
hi Search ctermbg=black ctermfg=white guibg=#000000 guifg=#FFFFFF
hi CurSearch ctermbg=red ctermfg=black guibg=#FF0000 guifg=#000000

" Vimdiff coloring
if &diff
    highlight DiffAdd guibg=#31C110 guifg=#000000
    highlight DiffDelete guibg=#FF0000 guifg=#000000
    highlight DiffChange guibg=#20FFFF guifg=#000000
    highlight DiffText guibg=#FFFF00 guifg=#000000
    highlight VertSplit guifg=#2a2a2a guibg=#2a2a2a
endif

" Latex compilation
function! LatexPDFCompile()
    call system('docker image inspect latex >/dev/null 2>&1')

    if v:shell_error == 0
        " % = current file loaded into vim with relative path
        " :t - tail - cut off everything before and including the last '/'
        " :p - absolute path
        " :h - head - cut off everything after and including the last '/'
        let l:tex_file = expand('%:t')
        let l:tex_dir = expand('%:p:h')
        let l:pdf_dir = fnamemodify(l:tex_dir, ':h') . '/pdf'
        let l:uid = trim(system('id -u'))
        let l:gid = trim(system('id -g'))

        execute '!mkdir -p ' . l:pdf_dir

        execute '!docker run --rm ' .
                \ '-u ' . l:uid . ':' . l:gid . ' ' .
                \ '--mount type=bind,src=' . l:tex_dir .
                \ ',dst=/tex,ro --mount type=bind,src=' . l:pdf_dir .
                \ ',dst=/pdf latex ' . l:tex_file
    else
        echo "ERROR: Docker container 'latex' does not exist"
    endif
endfunction

augroup LatexAutoCompile
    autocmd!
    autocmd BufWritePost *.tex call LatexPDFCompile()
augroup END

" Source local vim rules
if filereadable(expand("$HOME/.vimrc.local"))
  source "$HOME/.vimrc.local"
endif
