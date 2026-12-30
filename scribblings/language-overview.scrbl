#lang scribble/manual
@title[#:tag "modes"]{Three Language Modes}

@section{Full Moonlogic}
@defmodulelang[moonlogic]

Use @tt{#lang moonlogic} to enable indentation syntax and all
Moonlogic vocabulary. The language exports Racket's usual bindings,
except that the numeric equality predicate @tt{=} is replaced by
Moonlogic's infix arithmetic form.

@verbatim|{
#lang moonlogic
var total = 2 + 3 * 4
prn total
}|

The result is @tt{14}. To compare values use @tt{equal?} or the
Moonlogic comparison form, such as @tt{(? x == y)}. For Racket's
numeric equality, import it under a different name.

@section{Syntax-only Moonlogic}

Use @tt{#lang moonlogic/syntax-only} to enable t3 syntax but keep
the ordinary bindings of @tt{#lang racket} unchanged:

@verbatim|{
#lang moonlogic/syntax-only
define (square x)
⇥* x x
displayln (= (square 3) 9)
}|

The result is @tt{#t}. This language does not automatically provide
Moonlogic's @tt{fn}, @tt{var}, or other additional vocabulary.

@section{Vocabulary only}

In an ordinary @tt{#lang racket} source file, write S-expressions
and import @racketmodname[moonlogic/vocabulary]:

@racketblock[
(require moonlogic/vocabulary)
(fn (square x) (infix= x * x))
(var n = 2 + 3 * 4)
(prn (square n))
(= 3 3)
]

The import uses the name @tt{infix=} so the original Racket
numeric equality @tt{=} remains available. Internally, @tt{var},
@tt{f.} and @tt{!} accept the original infix syntax.

For selective access to the original infix binding:

@racketblock[
(require (rename-in (only-in moonlogic/vocabulary/full =)
                    [= ml:=]))
(ml:= 10 + 20 * 3)
]

This evaluates to @tt{70}. Renaming avoids shadowing standard Racket
bindings.
