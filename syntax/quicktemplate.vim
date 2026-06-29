if exists("b:current_syntax")
  finish
endif

runtime! syntax/html.vim
unlet b:current_syntax

if get(g:, "quicktemplate_enable_go_syntax_in_tags", 1)
  syn include @qtGo syntax/go.vim
  unlet b:current_syntax
endif

syn case match

syn region qtCommentBlock start=/{%-\?\s*comment\_s*%}/ end=/{%-\?\s*endcomment\_s*%}/ keepend containedin=ALL contains=qtTodo
syn region qtPlainBlock start=/{%-\?\s*plain\_s*%}/ end=/{%-\?\s*endplain\_s*%}/ keepend containedin=ALL contains=NONE

if get(g:, "quicktemplate_enable_go_syntax_in_tags", 1)
  execute 'syn region qtTag start=/{%-\?/ end=/-\?%}/ keepend transparent containedin=ALL contains=qtTagOpen,qtTagClose,qtControl,qtDirective,qtOutput,qtOutputCall,qtOutputPrecision,qtOutputEq,qtTodo,qtGoExpr,@qtGo'
else
  execute 'syn region qtTag start=/{%-\?/ end=/-\?%}/ keepend transparent containedin=ALL contains=qtTagOpen,qtTagClose,qtControl,qtDirective,qtOutput,qtOutputCall,qtOutputPrecision,qtOutputEq,qtTodo'
endif

syn match qtTagOpen /{%-\?/ contained
syn match qtTagClose /-\?%}/ contained

syn match qtControl /\%({%-\?\)\@<=\s*\%(if\|elseif\|else\|endif\|for\|endfor\|switch\|case\|default\|endswitch\|return\|break\|continue\)\ze\%(\s\|-\?%}\)/ containedin=qtTag
syn match qtDirective /\%({%-\?\)\@<=\s*\%(func\|endfunc\|code\|package\|import\|cat\|interface\|comment\|endcomment\|plain\|endplain\|stripspace\|endstripspace\|collapsespace\|endcollapsespace\|newline\|space\|struct\|type\)\ze\%(\s\|-\?%}\)/ containedin=qtTag

" {%s x %}, {%s= x %}, {%f.2 x %}, {%dl x %}, {%qz x %}, {%uz x %}, {%= F() %}, {%=uh F() %}
syn match qtOutput /\%({%-\?\)\@<=\s*\zs\%(dul\|dl\|qz\|jz\|uz\|[sdfzqjuv]\)\ze\%(\.\d\+\)\?=\?\%(\s\|-\?%}\)/ containedin=qtTag
syn match qtOutputPrecision /\%({%-\?\)\@<=\s*\%(dul\|dl\|qz\|jz\|uz\|[sdfzqjuv]\)\zs\.\d\+\ze=\?\%(\s\|-\?%}\)/ containedin=qtTag
syn match qtOutputEq /\%({%-\?\)\@<=\s*\%(dul\|dl\|qz\|jz\|uz\|[sdfzqjuv]\)\%(\.\d\+\)\?\zs=\ze\%(\s\|-\?%}\)/ containedin=qtTag
syn match qtOutputCall /\%({%-\?\)\@<=\s*\zs=\%(uh\|qh\|jh\|h\|u\|q\|j\)\?\ze\%(\s\|-\?%}\)/ containedin=qtTag

if get(g:, "quicktemplate_enable_go_syntax_in_tags", 1)
  " Parse only the expression tail with Go syntax, not the tag prefix itself.
  syn region qtGoExpr start=/\%({%-\?\s*\S\+\s\+\)\zs/ end=/\ze\s*-\?%}/ contained transparent containedin=qtTag contains=@qtGo,qtGoSelector,qtGoIdent,qtGoOperator
  syn match qtGoSelector /\.\h\w*/ contained
  syn match qtGoIdent /\<\h\w*\>/ contained
  syn match qtGoOperator /[-+*\/%!=<>|&:]\+/ contained
endif

syn keyword qtTodo TODO FIXME XXX NOTE BUG HACK contained

hi def link qtCommentBlock Comment
hi def link qtPlainBlock String
hi def link qtTagOpen Delimiter
hi def link qtTagClose Delimiter
hi def link qtControl Conditional
hi def link qtDirective Keyword
hi def link qtOutput Special
hi def link qtOutputCall Special
hi def link qtOutputModifier qtOutputCall
hi def link qtOutputPrecision Number
hi def link qtOutputEq Operator
hi def link qtTodo Todo
hi def link qtGoSelector Identifier
hi def link qtGoIdent Identifier
hi def link qtGoOperator Operator

let b:current_syntax = "quicktemplate"
