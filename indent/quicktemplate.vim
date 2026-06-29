if exists("b:did_indent")
  finish
endif

let b:did_indent = 1
setlocal indentexpr=GetQuicktemplateIndent(v:lnum)
setlocal indentkeys=o,O,*<Return>,0{%,0%},0{%-,-%}

function! s:IsOpenTag(tag) abort
  return a:tag =~# '^\s*\%(func\|if\|for\|switch\|comment\|plain\|stripspace\|collapsespace\)\>'
endfunction

function! s:IsCloseTag(tag) abort
  return a:tag =~# '^\s*end\(func\|if\|for\|switch\|comment\|plain\|stripspace\|collapsespace\)\>'
endfunction

function! s:IsMidTag(tag) abort
  return a:tag =~# '^\s*\%(elseif\|else\|case\|default\)\>'
endfunction

let s:void_tags = {
      \ 'area': 1, 'base': 1, 'br': 1, 'col': 1, 'embed': 1, 'hr': 1,
      \ 'img': 1, 'input': 1, 'link': 1, 'meta': 1, 'param': 1,
      \ 'source': 1, 'track': 1, 'wbr': 1,
      \ }

function! s:EachTag(line) abort
  let tags = []
  let start = 0
  while 1
    let ms = match(a:line, '{%-\?\s*\zs.\{-}\ze-\?%}', start)
    if ms < 0
      break
    endif
    let tag = matchstr(a:line, '{%-\?\s*\zs.\{-}\ze-\?%}', start)
    call add(tags, tag)
    let start = ms + strlen(tag) + 4
  endwhile
  return tags
endfunction

function! s:QuicktemplateDelta(line) abort
  let delta = 0
  for tag in s:EachTag(a:line)
    if s:IsOpenTag(tag)
      let delta += 1
    elseif s:IsCloseTag(tag)
      let delta -= 1
    endif
  endfor
  return delta
endfunction

function! s:StripQtpl(line) abort
  return substitute(a:line, '{%-\?\s*.\{-}\s*-\?%}', '', 'g')
endfunction

function! s:HtmlTags(line) abort
  let l = s:StripQtpl(a:line)
  let tags = []
  let start = 0
  while 1
    let ms = match(l, '<\s*/\?\s*[A-Za-z][A-Za-z0-9:-]*\%(\s\+[^>]*\)\?\s*/\?>', start)
    if ms < 0
      break
    endif
    let t = matchstr(l, '<\s*/\?\s*[A-Za-z][A-Za-z0-9:-]*\%(\s\+[^>]*\)\?\s*/\?>', start)
    call add(tags, t)
    let start = ms + strlen(t)
  endwhile
  return tags
endfunction

function! s:HtmlDelta(line) abort
  let delta = 0
  for t in s:HtmlTags(a:line)
    let is_close = t =~# '^<\s*/'
    let name = tolower(matchstr(t, '^<\s*/\?\s*\zs[A-Za-z][A-Za-z0-9:-]*\ze'))
    let self_close = t =~# '/\s*>$' || has_key(s:void_tags, name)
    if is_close
      let delta -= 1
    elseif !self_close
      let delta += 1
    endif
  endfor
  return delta
endfunction

function! s:DepthBefore(lnum, delta_fn) abort
  let depth = 0
  for i in range(1, a:lnum - 1)
    let depth += call(a:delta_fn, [getline(i)])
    if depth < 0
      let depth = 0
    endif
  endfor
  return depth
endfunction

function! s:CurrentLineAdjust(line) abort
  if a:line =~# '^\s*{%-\?\s*end\(func\|if\|for\|switch\|comment\|plain\|stripspace\|collapsespace\)\>'
    return -1
  endif
  if a:line =~# '^\s*{%-\?\s*\%(elseif\|else\|case\|default\)\>'
    return -1
  endif
  return 0
endfunction

function! s:CurrentHtmlAdjust(line) abort
  return s:StripQtpl(a:line) =~# '^\s*</' ? -1 : 0
endfunction

function! GetQuicktemplateIndent(lnum) abort
  let qdepth = s:DepthBefore(a:lnum, function('s:QuicktemplateDelta')) + s:CurrentLineAdjust(getline(a:lnum))
  let hdepth = s:DepthBefore(a:lnum, function('s:HtmlDelta')) + s:CurrentHtmlAdjust(getline(a:lnum))
  let out = (qdepth + hdepth) * shiftwidth()
  return out < 0 ? 0 : out
endfunction
