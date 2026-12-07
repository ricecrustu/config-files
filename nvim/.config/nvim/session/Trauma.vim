let SessionLoad = 1
let s:so_save = &g:so | let s:siso_save = &g:siso | setg so=0 siso=0 | setl so=-1 siso=-1
let v:this_session=expand("<sfile>:p")
doautoall SessionLoadPre
silent only
silent tabonly
cd ~/Documents/Research/Trauma
if expand('%') == '' && !&modified && line('$') <= 1 && getline(1) == ''
  let s:wipebuf = bufnr('%')
endif
let s:shortmess_save = &shortmess
set shortmess+=aoO
badd +1 src/trauma/finetune/diarization/diarization_correct.py
badd +715 src/trauma/data_processing/curate_history_data.py
badd +18 ~/Documents/Research/Trauma/src/trauma/finetune/train_config.py
badd +292 ~/Documents/Research/Trauma/src/trauma/llms/src/llms/configs/finetune_config.py
badd +140 ~/Documents/Research/Trauma/src/trauma/finetune/pipeline.py
badd +23 src/trauma/slurm/test.sh
badd +72 ~/Documents/Research/Trauma/src/trauma/llms/src/llms/finetuner/sft.py
badd +91 src/trauma/llms/src/llms/finetuner/memory.py
badd +18 src/trauma/finetune/_run.py
badd +303 ~/Documents/Research/Trauma/src/trauma/evaluation/hierarchical.py
badd +73 ~/Documents/Research/Trauma/src/trauma/finetune/_test_run.py
badd +134 src/trauma/assessment/evaluation_funcs.py
badd +220 src/trauma/CAPS/variables/full/CAPS5.json
badd +6 src/trauma/results/qwen/qwen38_27b_lora_base_generation_14113/references/generation_metrics_bak.json
badd +365 src/trauma/evaluation/cap_rules.py
badd +273 src/trauma/evaluation/error_report.py
badd +34 ~/Documents/Research/Trauma/src/trauma/CAPS/variables/full/LBI.json
badd +1034 src/trauma/finetune/diarization/test_data/gpt/diarization_test_prompts.jsonl
badd +79 src/trauma/prompts/diarization/v1.yaml
badd +56 ~/Documents/Research/Trauma/src/trauma/configs/finetune/qwen_base_measure.toml
badd +37 src/trauma/configs/finetune/qwen_base_category.toml
badd +11 src/trauma/configs/finetune/qwen_base_scale.toml
badd +97 src/trauma/data_processing/note_slots.py
badd +36 src/trauma/data/notes_var/prompts/claude/v1/critaprobenotes_result.json
badd +1 src/trauma/results/qwen/qwen38_27b_lora_base_generation_47420/references/generation_metrics.json
badd +307 ~/Documents/Research/Trauma/src/trauma/evaluation/metrics.py
badd +26 src/trauma/evaluation/generate_metric_options.py
badd +69 src/trauma/results/qwen/qwen38_27b_lora_base_generation_14113/references/generation_metrics.json
badd +5 src/trauma/results/qwen/qwen38_27b_lora_base_generation_47430/references/category_wrong_predictions.txt
badd +36 src/trauma/CAPS/variables/full/THH.json
badd +37 ~/Documents/Research/Trauma/src/trauma/slurm/sft_1gpu.sh
badd +1 src/trauma/results/qwen/qwen38_27b_lora_diarized_generation_48610/references/generation_metrics.json
badd +117 src/trauma/results/qwen/qwen38_27b_lora_diarized_generation_48610/references/generation_index.jsonl
badd +215 src/trauma/data/by_var_type_diarized_corrected/test/scale.jsonl
badd +131 src/trauma/configs/finetune/gemma_base_scale.toml
badd +828 ~/Documents/Research/Trauma/src/trauma/llms/src/llms/finetuner/base.py
badd +16 src/trauma/llms/src/llms/finetuner/_test.py
badd +50 src/trauma/llms/src/llms/formatter/_test.py
badd +286 ~/Documents/Research/Trauma/src/trauma/llms/src/llms/formatter/local_formatter.py
badd +4 src/trauma/configs/finetune/sft_test.toml
badd +213 src/trauma/llms/src/llms/finetuner/data_filtering.py
badd +209 src/trauma/llms/src/llms/finetuner/data_loading.py
badd +119 ~/Documents/Research/Trauma/src/trauma/llms/src/llms/evaluator/generate.py
badd +17 src/trauma/data/notes_var/prompts/manual/critaprobenotes.json
badd +9 src/trauma/slurm/runpod.sh
badd +29 src/trauma/results/qwen/qwen38_27b_lora_diarized_generation_48514/references/generation_metrics.json
argglobal
%argdel
edit src/trauma/results/qwen/qwen38_27b_lora_diarized_generation_48514/references/generation_metrics.json
let s:save_splitbelow = &splitbelow
let s:save_splitright = &splitright
set splitbelow splitright
wincmd _ | wincmd |
vsplit
wincmd _ | wincmd |
vsplit
2wincmd h
wincmd w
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
exe 'vert 1resize ' . ((&columns * 89 + 73) / 147)
exe 'vert 2resize ' . ((&columns * 28 + 73) / 147)
exe 'vert 3resize ' . ((&columns * 28 + 73) / 147)
argglobal
balt ~/Documents/Research/Trauma/src/trauma/evaluation/metrics.py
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
let s:l = 32 - ((23 * winheight(0) + 19) / 38)
if s:l < 1 | let s:l = 1 | endif
keepjumps exe s:l
normal! zt
keepjumps 32
normal! 0
wincmd w
argglobal
if bufexists(fnamemodify("src/trauma/configs/finetune/sft_test.toml", ":p")) | buffer src/trauma/configs/finetune/sft_test.toml | else | edit src/trauma/configs/finetune/sft_test.toml | endif
if &buftype ==# 'terminal'
  silent file src/trauma/configs/finetune/sft_test.toml
endif
balt src/trauma/results/qwen/qwen38_27b_lora_diarized_generation_48514/references/generation_metrics.json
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
let s:l = 133 - ((24 * winheight(0) + 19) / 38)
if s:l < 1 | let s:l = 1 | endif
keepjumps exe s:l
normal! zt
keepjumps 133
normal! 0
wincmd w
argglobal
if bufexists(fnamemodify("src/trauma/slurm/test.sh", ":p")) | buffer src/trauma/slurm/test.sh | else | edit src/trauma/slurm/test.sh | endif
if &buftype ==# 'terminal'
  silent file src/trauma/slurm/test.sh
endif
balt src/trauma/configs/finetune/gemma_base_scale.toml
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
let s:l = 20 - ((14 * winheight(0) + 19) / 38)
if s:l < 1 | let s:l = 1 | endif
keepjumps exe s:l
normal! zt
keepjumps 20
normal! 049|
wincmd w
exe 'vert 1resize ' . ((&columns * 89 + 73) / 147)
exe 'vert 2resize ' . ((&columns * 28 + 73) / 147)
exe 'vert 3resize ' . ((&columns * 28 + 73) / 147)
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
