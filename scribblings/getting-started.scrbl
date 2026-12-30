#lang scribble/manual
@title[#:tag "start"]{Getting Started}

Install Racket first. While the packages are not yet registered in the
package catalog, run the following commands in a terminal:

@verbatim|{
raco pkg install --auto https://github.com/h-shigeta/t3.git
raco pkg install --auto https://github.com/h-shigeta/moonlogic.git
}|

If t3 is already installed, omit the first command. If using a local
checkout, use @tt{raco pkg install --auto --name moonlogic --copy .}
from its root instead of the second command. Moonlogic targets t3
0.9.3 or a compatible later version.

Create @tt{hello.rkt} with the following contents. Here and in other
surface-syntax examples, the glyph @tt{⇥} indicates one actual TAB;
replace it with a TAB, not spaces.

@verbatim|{
#lang moonlogic

fn (square x)
⇥= x * x

prn (square 5)
}|

Run @tt{racket hello.rkt}. It prints @tt{25}. The equivalent
ordinary Racket program uses the importable vocabulary:

@racketblock[
(require moonlogic/vocabulary)
(fn (square x) (infix= x * x))
(prn (square 5))
]

The package includes examples in @tt{examples/}. Run
@tt{raco test -p moonlogic} to execute its test suite, and
@tt{raco docs moonlogic} to browse this manual after installation.
