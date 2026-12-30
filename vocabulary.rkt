#lang racket/base

;; Collision-safe vocabulary for ordinary #lang racket programs.
;; `=` is already provided by #lang racket, so the Moonlogic infix
;; syntax is exported as `infix=` instead. All other names are unchanged.
;; `var` and `!` still use the original infix implementation internally.

(require (except-in "private/vocabulary-core.rkt" =)
         (rename-in (only-in "private/vocabulary-core.rkt" =)
                    [= infix=]))

(provide fn var f. ? @ ! dict make-table pr prn infix=)
