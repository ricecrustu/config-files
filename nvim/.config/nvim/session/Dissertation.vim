let SessionLoad = 1
let s:so_save = &g:so | let s:siso_save = &g:siso | setg so=0 siso=0 | setl so=-1 siso=-1
let v:this_session=expand("<sfile>:p")
doautoall SessionLoadPre
silent only
silent tabonly
cd ~/Documents/PaperWriting/Dissertation
if expand('%') == '' && !&modified && line('$') <= 1 && getline(1) == ''
  let s:wipebuf = bufnr('%')
endif
let s:shortmess_save = &shortmess
set shortmess+=aoO
badd +408 drafting.md
badd +6 tex/data_enrich.tex
badd +69 dissertation.tex
badd +526 ~/Documents/PaperWriting/report/report.tex
badd +568 tex/framework.tex
badd +533 tex/approach.tex
badd +5 tex/sft.tex
badd +31 tex/sufficiency.tex
badd +1239 references.bib
badd +94 tex/conclusion.tex
badd +164 tex/introduction.tex
badd +42 special-pages/abstract.tex
badd +1 tex/experiments.tex
badd +23 special-pages/acknowledgments.tex
badd +58 special-pages/approval-sheet.tex
argglobal
%argdel
edit special-pages/acknowledgments.tex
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
exe 'vert 1resize ' . ((&columns * 147 + 74) / 149)
exe 'vert 2resize ' . ((&columns * 1 + 74) / 149)
argglobal
balt tex/sft.tex
setlocal foldmethod=manual
setlocal foldexpr=v:lua.require'utils.treesitter'.foldexpr()
setlocal foldmarker={{{,}}}
setlocal foldignore=#
setlocal foldlevel=98
setlocal foldminlines=1
setlocal foldnestmax=20
setlocal foldenable
silent! normal! zE
let &fdl = &fdl
let s:l = 23 - ((22 * winheight(0) + 20) / 40)
if s:l < 1 | let s:l = 1 | endif
keepjumps exe s:l
normal! zt
keepjumps 23
normal! 074|
wincmd w
argglobal
if bufexists(fnamemodify("special-pages/approval-sheet.tex", ":p")) | buffer special-pages/approval-sheet.tex | else | edit special-pages/approval-sheet.tex | endif
if &buftype ==# 'terminal'
  silent file special-pages/approval-sheet.tex
endif
balt dissertation.tex
setlocal foldmethod=manual
setlocal foldexpr=v:lua.require'utils.treesitter'.foldexpr()
setlocal foldmarker={{{,}}}
setlocal foldignore=#
setlocal foldlevel=99
setlocal foldminlines=1
setlocal foldnestmax=20
setlocal foldenable
silent! normal! zE
let &fdl = &fdl
let s:l = 56 - ((29 * winheight(0) + 20) / 40)
if s:l < 1 | let s:l = 1 | endif
keepjumps exe s:l
normal! zt
keepjumps 56
normal! 07|
wincmd w
exe 'vert 1resize ' . ((&columns * 147 + 74) / 149)
exe 'vert 2resize ' . ((&columns * 1 + 74) / 149)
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
