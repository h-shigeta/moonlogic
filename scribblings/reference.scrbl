#lang scribble/manual
@(require (for-label racket/base racket/contract
                     moonlogic/vocabulary))

@title[#:tag "reference"]{Module and API Reference}

@defmodule[moonlogic/vocabulary]

This is the collision-safe vocabulary for ordinary Racket modules.

@defform[(fn (name . formals) body ...+)]{
Defines a Racket function, equivalent to the function form of
@racket[define].}

@defform*[[(var name <- expr)
           (var name = infix-expr ...+)
           (var name1 name2 name ... <- producer)]]{
Defines one variable from an expression, one from infix arithmetic,
or several from a multiple-value expression.}

@defform*[[(f. arg ... -> body ...+)
           (f. arg ... = infix-expr ...+)]]{
Produces a lambda with the supplied arguments and body.}

@defform[(infix= term ...+)]{
Expands an arithmetic expression into Racket's prefix arithmetic.
The name is @tt{=} in the full Moonlogic language. See
@secref["vocabulary"] for operators and precedence.}

@defform[(? term ...+)]{
Expands comparisons and logical expressions, or a supported quantifier
form. See @secref["vocabulary"].}

@defform[(|@| collection key ...+)]{
Reads from collections, nesting the lookups for multiple keys.
A bare key is quoted; an unquote key is evaluated.}

@defform[(! target operation ...+)]{
Rebinds a variable or updates a reference path by copying modified
containers and rebinding its root variable.}

@defform*[[(dict [key value] ...)
           (dict #:mutable [key value] ...)]]{
Produces an immutable or mutable hash, respectively.}

@defform*[[(make-table [column ...] [value ...] ...)
           (make-table #:mutable [column ...] [value ...] ...)]]{
Produces a list of row hashes. Row widths must equal the column count.}

@defproc[(pr [value any/c] ...) void?]{
Displays successive values with no separators or trailing newline.}

@defproc[(prn [value any/c] ...) void?]{
Displays successive values and a trailing newline.}

@section{Other entry points}

@itemlist[
 @item{@racketmodname[moonlogic] is the module language behind
 @tt{#lang moonlogic}. Its infix macro is named @tt{=}.}
 @item{@tt{#lang moonlogic/syntax-only} uses the t3 reader with standard
 Racket bindings.}
 @item{@tt{moonlogic/vocabulary/full} exports the original
 vocabulary including @tt{=}; import it selectively if using regular
 Racket.}
 @item{@racketmodname[t3] exposes the independent Reader/Writer API.
 Use its @tt{read-t3}, @tt{read-t3-syntax} and @tt{write-t3} directly
 when working with data rather than evaluating a Moonlogic module.
 The adapter under @tt{moonlogic/private/} is not a stable public API.}
]
