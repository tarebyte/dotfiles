source $VIMRUNTIME/defaults.vim

set nomodeline
" GHSA-f7c2-f595-5frh also affects commands in tags files.
if !has('patch-9.2.1608')
  set tags=
endif
