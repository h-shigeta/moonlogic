#lang scribble/manual
@title[#:tag "limits"]{Current Scope and Future Work}

Moonlogic 0.3.0 is an experimental package. The vocabulary does not
include @tt{const}, an alternative @tt{:} definition keyword, Japanese
syntax aliases, or a conditional-body @tt{f.} form. Existing bindings
remain mutable according to ordinary Racket semantics.

Version 0.9.3 of the t3 dependency does not read multiline datums,
multiline block comments, a top-level atom or a top-level empty list.
These are reader design questions, not additional Moonlogic syntax.

Possible future additions include a dedicated interactive REPL,
Expeditor integration, DrRacket-aware editing, and optional libraries
and macros. None are required to use the current language modes.
The project is distributed under the MIT license. Source, tests and
development specification are available in the
@hyperlink["https://github.com/h-shigeta/moonlogic"]{repository}.
