#lang scribble/manual
@title[#:tag "design"]{Implementation and Literate Development}

The two module readers use Racket's @racketmodname[syntax/module-reader]
and a thin private adapter to call the public t3 reader. The adapter
keeps the prototype's reader function names for internal compatibility.
There is no second parser in Moonlogic.

The full language module combines the standard Racket environment and
Moonlogic's macro/function vocabulary, replacing numeric equality
only in its own module language. Ordinary Racket callers get a
conflict-safe vocabulary export, and the full original vocabulary is
available for explicit selective imports.

Macro expansion is performed by Racket. Operations on collections use
ordinary Racket values and functions: hashes, lists, vectors, and
procedures. The root update operation uses @racket[set!] while nested
data updates rebuild the modified path.

The canonical source is @tt{moonlogic.org}. It contains the code,
tests, package metadata, README files, Scribble source and development
specification. Emacs Org Babel tangles these files. The generated
sources are also distributed, so Emacs is only needed to edit the
literate source and regenerate its outputs.

@verbatim|{
emacs --batch -Q --eval "(require 'org)" --eval "(require 'ob-tangle)" --eval '(org-babel-tangle-file "moonlogic.org")'
raco test -p moonlogic
}|
