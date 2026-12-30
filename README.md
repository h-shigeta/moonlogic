# Moonlogic 0.3.0

[日本語](README.ja.md) · [Development specification (Japanese)](moonlogic-spec-v0.3.0.md)

**Less typing, more coding.**

Moonlogic is a small Racket language extension combining the
[TAB-indented t3-form syntax](https://github.com/h-shigeta/t3) with
optional concise macros and functions. It uses Racket's existing
evaluation, module and macro systems rather than a separate runtime.

## Install

Until both packages are listed in the Racket package catalog, install
the dependency first, then Moonlogic:

```sh
raco pkg install --auto https://github.com/h-shigeta/t3.git
raco pkg install --auto https://github.com/h-shigeta/moonlogic.git
```

If `t3` is already installed, only the second command is needed.
For a checked-out copy of Moonlogic, use
`raco pkg install --auto --name moonlogic --copy .` instead of the second
command. Moonlogic 0.3.0 targets t3 0.9.3 or a compatible later version. Racket package metadata uses the equivalent version `0.3` (Racket does not accept a trailing zero in a third version component).

## Three ways to use Moonlogic

### 1. `#lang moonlogic`: t3 syntax and Moonlogic vocabulary

```text
#lang moonlogic

fn (square x)
	= x * x

prn (square 5)
```

Save as a file and run it with `racket file.rkt`. It prints `25`.
Indentation must consist of actual TAB characters; spaces do not indent.

### 2. `#lang moonlogic/syntax-only`: t3 syntax, standard Racket bindings

```text
#lang moonlogic/syntax-only

define (square x)
	* x x

displayln (square 5)
```

### 3. Regular Racket with Moonlogic macros

```racket
#lang racket
(require moonlogic/vocabulary)

(fn (square x) (infix= x * x))
(var n = 1 + 2 * 3)
(prn (square n)) ; 49
```

This retains Racket's numeric `=`. In the full Moonlogic language,
`=` names its infix arithmetic macro instead; ordinary Racket programs
get that macro as `infix=`.

## Vocabulary

| Form | Purpose |
| --- | --- |
| `fn`, `var`, `f.` | Function, variable and anonymous function definitions |
| `=` / `infix=`, `?` | Infix arithmetic and logical conditions, including quantifiers |
| `@`, `!` | Generic nested collection access and copy-on-write updates |
| `dict`, `make-table` | Construct dictionaries and tables |
| `pr`, `prn` | Display values, with or without a trailing newline |

For example, with `#lang moonlogic`:

```text
var person <- (dict [name "Alice"] [score 10])
! (@ person score) += 5
prn (@ person score)
```

This prints `15`. Updates rebind the root variable to a new
structure rather than mutating an aliased collection.

## Documentation and development

The English [Scribble manual](scribblings/moonlogic.scrbl) covers the
syntax, three language modes, vocabulary, examples, limitations and
public modules. After installation open it using:

```sh
raco docs moonlogic
```

The canonical literate source is [moonlogic.org](moonlogic.org).
Implementation, tests, README files, manual and the development
specification are maintained there; their generated files are committed
to the repository so installation does not require Emacs.

```sh
emacs --batch -Q --eval "(require 'org)" --eval "(require 'ob-tangle)" --eval '(org-babel-tangle-file "moonlogic.org")'
raco test -p moonlogic
```

See [CHANGELOG.md](CHANGELOG.md) and [VALIDATION.md](VALIDATION.md).
The language remains experimental. The independent t3 reader does not
support multiline datums in version 0.9.3, and no custom REPL or type
system is included.

## License

[MIT License](LICENSE).
