" VimTeX viewer adapter that opens compiled PDFs in the integrated Neovim PDF reader.
" Loaded when g:vimtex_view_method = 'workspace'.

function! vimtex#view#workspace#new() abort " {{{1
  return s:viewer.init()
endfunction

" }}}1

let s:viewer = vimtex#view#_template#new({
      \ 'name' : 'Workspace',
      \ })

function! s:viewer._check() abort " {{{1
  return v:true
endfunction

" }}}1

function! s:viewer._start(file) dict abort " {{{1
  call luaeval("require('workspace.pdf').view_from_vimtex(_A)", a:file)
endfunction

" }}}1

function! s:viewer._exists() dict abort " {{{1
  return v:false
endfunction

" }}}1
