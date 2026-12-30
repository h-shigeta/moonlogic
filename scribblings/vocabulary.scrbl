#lang scribble/manual
@title[#:tag "vocabulary"]{The Vocabulary}

Examples in S-expression notation can be used directly in ordinary
Racket after importing @racketmodname[moonlogic/vocabulary].
In a full Moonlogic file, write the same forms with t3 indentation,
and use @tt{=} instead of @tt{infix=}.

@section{Definitions and anonymous functions}

@racketblock[
(fn (add x y) (infix= x + y))
(var n <- (add 2 3))
(var total = 1 + 2 * 3)
(var x y <- (values 10 20))
(map (f. x = x * x) '(1 2 3))
(map (f. x y -> (+ x y)) '(1 2) '(3 4))
]

@tt{fn} defines a Racket function, using Racket's usual function
formals. @tt{var} defines a variable from one prefix expression
(@tt{<-}), an infix arithmetic expression (@tt{=}), or a multiple-value
producer. @tt{f.} produces a lambda with zero or more named arguments;
@tt{->} accepts one or more body expressions and @tt{=} accepts an
infix arithmetic body.

@section{Arithmetic}

@racketblock[
(infix= 10 + 20 * 3)
(infix= (10 + 2) * 3)
(infix= 20 * 6 mod 4)
(infix= 10 - 3 - 2)
(infix= - 2 * 3)
(infix= (% max 1 2 3))
]

The respective results are @tt{70}, @tt{36}, @tt{0}, @tt{5},
@tt{-6} and @tt{3}. Multiplication, division and @tt{mod}
bind more tightly than addition and subtraction. Operators at the
same binary precedence associate left. Unary plus and minus and
parenthesized groups are supported. The explicit @tt{%} form
preserves a Racket application; a single Racket expression can also
be used as an operand.

@section{Conditions}

@racketblock[
(? 1 + 2 * 3 == 7 and 4 > 2)
(? not 1 > 2)
(? ∀ x ∈ '(2 4 6) (x mod 2 == 0))
(? ∃ x ∈ '(1 3 4) (x > 3))
(? for-all x in '(2 4 6) (x mod 2 == 0))
(? for-some x in '(1 3 4) (x > 3))
]

Each example is true. Comparison operators are @tt{==}, @tt{!=},
@tt{<}, @tt{<=}, @tt{>}, and @tt{>=}. Equality and inequality use
Racket's @racket[equal?]; numerical comparisons use the corresponding
Racket primitives. Logical operators are @tt{not}, @tt{and}, @tt{or},
with @tt{and} binding more tightly than @tt{or}. The quantifier forms
use @racket[andmap] and @racket[ormap] over lists.

@section{Data and generic access}

@racketblock[
(var person <- (dict [name "Alice"] [score 10]))
(|@| person name)
(var key-name <- 'score)
(|@| person ,key-name)
(|@| '(10 20 30) 1)
(var rows <- (make-table [id name] [1 "Alice"] [2 "Bob"]))
(|@| rows 1 name)
]

@tt|{@}| applies @racket[list-ref], @racket[vector-ref],
@racket[hash-ref], or a one-argument procedure depending on the
target. Lists and vectors use zero-based indices. Multiple keys
traverse nested data. Bare keys are literal, explicitly quoted keys
are retained, and an unquoted key (such as @tt{,key-name}) is evaluated.

@tt{dict} creates a hash from key/value pairs. @tt{make-table} creates
a list of hashes with named columns and requires each row to have the
same width as the column list. Both use immutable hashes by default;
the option @racket[#:mutable] creates mutable hashes.

@section{Updates}

@racketblock[
(var score = 10)
(! score += 5)
(var person <- (dict [score 10]))
(! (|@| person score) += 5)
(! (|@| person score) <- 20)
]

Update a variable or a nested reference whose root is a variable.
The update operators @tt{=}, @tt{+=}, @tt{-=}, @tt{*=} and @tt{/=}
consume infix arithmetic; @tt{<-}, @tt{←}, or a single value expression
accept an ordinary value. The target root is rebound with Racket's
@racket[set!]. Nested updates copy the modified path, even when an
underlying hash or vector is mutable; they do not directly mutate aliased
containers. Unchanged subobjects may still be shared. Procedures can
be accessed but are not collection update targets.

@section{Output}

@racketblock[
(pr "hello" ", " "world")
(prn "hello" ", " "world")
]

Both display their arguments consecutively, using Racket's
@racket[display]. The second adds a trailing newline. Both return
the void value.
