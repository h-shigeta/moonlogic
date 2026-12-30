#lang scribble/manual
@title[#:tag "examples"]{Examples}

@section{A small calculation}

@verbatim|{
#lang moonlogic

fn (square x)
⇥= x * x

var xs <- '(1 2 3 4 5)
prn (map square xs)
}|

Replace @tt{⇥} with a TAB. This displays
@tt{(1 4 9 16 25)}.

@section{Working with records}

@verbatim|{
#lang moonlogic

var users <- (make-table [name score] ["Alice" 10] ["Bob" 20])
! (@ users 0 score) += 5
prn (@ users 0 score)
}|

This displays @tt{15}. The following ordinary Racket example shows why
a nested update should not alter the original object through an alias.

@racketblock[
(require moonlogic/vocabulary)
(var original <- (dict #:mutable [score 3]))
(var changed <- original)
(! (|@| changed score) += 7)
(prn (|@| original score))
(prn (|@| changed score))
]

It prints @tt{3} and then @tt{10}.
