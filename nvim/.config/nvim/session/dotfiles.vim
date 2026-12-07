let SessionLoad = 1
let s:so_save = &g:so | let s:siso_save = &g:siso | setg so=0 siso=0 | setl so=-1 siso=-1
let v:this_session=expand("<sfile>:p")
doautoall SessionLoadPre
silent only
silent tabonly
cd ~/dotfiles
if expand('%') == '' && !&modified && line('$') <= 1 && getline(1) == ''
  let s:wipebuf = bufnr('%')
endif
let s:shortmess_save = &shortmess
set shortmess+=aoO
badd +65 ~/dotfiles/nvim/.config/nvim/lua/plugins/lang/markview.lua
badd +43 ~/dotfiles/bash_scripts/raycast/launcher_template
badd +2 bash_scripts/raycast/wechat.sh
badd +17 herdr/.config/herdr/plugins/config/cloudmanic.herdr-plus/projects/notes.toml
badd +516 ~/dotfiles/karabiner/.config/karabiner/assets/complex_modifications/mouse_mode.json
badd +5 ~/dotfiles/herdr/.config/herdr/plugins/config/cloudmanic.herdr-plus/projects/paper.toml
badd +8 ~/dotfiles/herdr/.config/herdr/plugins/config/cloudmanic.herdr-plus/projects/ssh.toml
badd +33 ~/dotfiles/nvim/.config/nvim/utils/linter-config/latex_indent.yaml
badd +65 ~/dotfiles/nvim/.config/nvim/utils/linter-config/latex_indent.yaml.bak
badd +124 ~/dotfiles/nvim/.config/nvim/lua/plugins/coding/conform.lua
argglobal
%argdel
edit ~/dotfiles/nvim/.config/nvim/utils/linter-config/latex_indent.yaml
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
exe 'vert 1resize ' . ((&columns * 145 + 73) / 147)
exe 'vert 2resize ' . ((&columns * 1 + 73) / 147)
argglobal
balt ~/dotfiles/karabiner/.config/karabiner/assets/complex_modifications/mouse_mode.json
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
let s:l = 33 - ((26 * winheight(0) + 19) / 38)
if s:l < 1 | let s:l = 1 | endif
keepjumps exe s:l
normal! zt
keepjumps 33
normal! 03|
wincmd w
argglobal
if bufexists(fnamemodify("~/dotfiles/nvim/.config/nvim/utils/linter-config/latex_indent.yaml.bak", ":p")) | buffer ~/dotfiles/nvim/.config/nvim/utils/linter-config/latex_indent.yaml.bak | else | edit ~/dotfiles/nvim/.config/nvim/utils/linter-config/latex_indent.yaml.bak | endif
if &buftype ==# 'terminal'
  silent file ~/dotfiles/nvim/.config/nvim/utils/linter-config/latex_indent.yaml.bak
endif
balt ~/dotfiles/nvim/.config/nvim/lua/plugins/coding/conform.lua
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
let s:l = 106 - ((28 * winheight(0) + 19) / 38)
if s:l < 1 | let s:l = 1 | endif
keepjumps exe s:l
normal! zt
keepjumps 106
normal! 09|
wincmd w
exe 'vert 1resize ' . ((&columns * 145 + 73) / 147)
exe 'vert 2resize ' . ((&columns * 1 + 73) / 147)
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
