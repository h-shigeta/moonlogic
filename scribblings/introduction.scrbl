#lang scribble/manual
@title[#:tag "intro"]{Introduction}

Moonlogic is a small language extension for Racket. It offers two
independent ideas: a TAB-indented surface syntax provided by
@hyperlink["https://github.com/h-shigeta/t3"]{t3-form}, and a
vocabulary of concise macros and functions that reuse Racket's
existing semantics.

You can choose the syntax and vocabulary independently. The language
does not implement a new compiler, runtime, static type system or
evaluation rule. Programs still use Racket's modules, macro expansion,
libraries and data types.

Version 0.3.0 replaces the prototype's embedded reader with the
independently distributed t3 package. Both language entry points read
through this shared dependency, leaving the Moonlogic implementation
responsible for language bindings rather than text parsing.
