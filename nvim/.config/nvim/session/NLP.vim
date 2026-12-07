let SessionLoad = 1
let s:so_save = &g:so | let s:siso_save = &g:siso | setg so=0 siso=0 | setl so=-1 siso=-1
let v:this_session=expand("<sfile>:p")
doautoall SessionLoadPre
silent only
silent tabonly
cd ~/Documents/Research/NLP
if expand('%') == '' && !&modified && line('$') <= 1 && getline(1) == ''
  let s:wipebuf = bufnr('%')
endif
let s:shortmess_save = &shortmess
set shortmess+=aoO
badd +9 src/nlp/LLM_from_scratch/Chapter_1/Chapter_1.md
badd +17 src/nlp/LLM_from_scratch/Chapter_2/Chapter_2.md
badd +15 src/nlp/zero_to_hero/makemore/makemore.py
badd +21 src/nlp/zero_to_hero/makemore/makemore.md
argglobal
%argdel
edit src/nlp/zero_to_hero/makemore/makemore.md
let s:save_splitbelow = &splitbelow
let s:save_splitright = &splitright
set splitbelow splitright
wincmd _ | wincmd |
vsplit
1wincmd h
wincmd w
let &splitbelow = s:save_splitbelow
let &splitright = s:save_splitright
wincmd t
let s:save_winminheight = &winminheight
let s:save_winminwidth = &winminwidth
set winminheight=0
set winheight=1
set winminwidth=0
set winwidth=1
exe 'vert 1resize ' . ((&columns * 119 + 97) / 194)
exe 'vert 2resize ' . ((&columns * 74 + 97) / 194)
argglobal
balt src/nlp/zero_to_hero/makemore/makemore.py
setlocal foldmethod=manual
setlocal foldexpr=v:lua.Tut.indentexpr()
setlocal foldmarker={{{,}}}
setlocal foldignore=#
setlocal foldlevel=99
setlocal foldminlines=1
setlocal foldnestmax=20
setlocal foldenable
silent! normal! zE
let &fdl = &fdl
let s:l = 21 - ((20 * winheight(0) + 26) / 53)
if s:l < 1 | let s:l = 1 | endif
keepjumps exe s:l
normal! zt
keepjumps 21
normal! 0
wincmd w
argglobal
if bufexists(fnamemodify("src/nlp/zero_to_hero/makemore/makemore.py", ":p")) | buffer src/nlp/zero_to_hero/makemore/makemore.py | else | edit src/nlp/zero_to_hero/makemore/makemore.py | endif
if &buftype ==# 'terminal'
  silent file src/nlp/zero_to_hero/makemore/makemore.py
endif
balt src/nlp/zero_to_hero/makemore/makemore.md
setlocal foldmethod=manual
setlocal foldexpr=v:lua.Tut.indentexpr()
setlocal foldmarker={{{,}}}
setlocal foldignore=#
setlocal foldlevel=99
setlocal foldminlines=1
setlocal foldnestmax=20
setlocal foldenable
silent! normal! zE
let &fdl = &fdl
let s:l = 15 - ((14 * winheight(0) + 26) / 53)
if s:l < 1 | let s:l = 1 | endif
keepjumps exe s:l
normal! zt
keepjumps 15
normal! 013|
wincmd w
exe 'vert 1resize ' . ((&columns * 119 + 97) / 194)
exe 'vert 2resize ' . ((&columns * 74 + 97) / 194)
tabnext 1
if exists('s:wipebuf') && len(win_findbuf(s:wipebuf)) == 0 && getbufvar(s:wipebuf, '&buftype') isnot# 'terminal'
  silent exe 'bwipe ' . s:wipebuf
endif
unlet! s:wipebuf
set winheight=1 winwidth=1
let &shortmess = s:shortmess_save
let &winminheight = s:save_winminheight
let &winminwidth = s:save_winminwidth
let s:sx = expand("<sfile>:p:r")."x.vim"
if filereadable(s:sx)
  exe "source " . fnameescape(s:sx)
endif
let &g:so = s:so_save | let &g:siso = s:siso_save
set hlsearch
nohlsearch
doautoall SessionLoadPost
unlet SessionLoad
" vim: set ft=vim :
