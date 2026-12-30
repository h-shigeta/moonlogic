#lang scribble/manual
@title[#:tag "syntax"]{t3-form Syntax}

Both Moonlogic languages use the independent
@hyperlink["https://github.com/h-shigeta/t3"]{t3 0.9.3 reader}.
The
@hyperlink["https://github.com/h-shigeta/t3/blob/main/t3-form-spec-v0.9.3.md"]{t3-form specification}
is the reference for lexical and structural rules. This chapter is
a short guide. The symbol @tt{⇥} in examples represents one TAB.

@section{Normal lines and nesting}

A normal nonempty line produces a list. Leading TABs specify its depth.
Top-level lines have depth zero; a deeper line creates a child list.

@verbatim|{
foo a
⇥bar b
⇥baz c
}|

This represents @racket[(foo a (bar b) (baz c))]. Skipping indentation
levels creates intermediate lists:

@verbatim|{
a
⇥b
⇥⇥⇥c
}|

This represents @racket[(a (b ((c))))].

@section{Dot lines}

A line beginning after its indentation with a dot and an ASCII space
appends its datums directly to the parent, without creating a list.

@verbatim|{
foo a
⇥bar b
⇥. c
⇥baz d
}|

This represents @racket[(foo a (bar b) c (baz d))].
A dot line does not open a new context. A subsequent deeper line
creates any missing parent; it does not reopen an earlier sibling.

@section{Lexical and document rules}

@itemlist[
 @item{Use UTF-8 and actual TABs for indentation. LF and CRLF are accepted.}
 @item{Space separates datums on active lines; TABs cannot separate tokens
 outside of literals or comments.}
 @item{Each datum must fit on one physical line. Inline parentheses,
 strings, symbols, quoted data and single-line comments use Racket's
 reader conventions.}
 @item{Blank lines and line-comment-only lines do not affect nesting.}
 @item{A document is an ordered forest of top-level nonempty lists,
 allowing zero or more forms. Top-level atoms and empty lists are
 not directly representable; a top-level dot line is invalid.}
]

Moonlogic adds no evaluation to the text-reading step. Its module reader
passes syntax objects to the selected Racket module language. The
structured E001--E006 diagnostics and portable source locations come
from the t3 dependency. See the t3 manual for the exact reader contracts.
