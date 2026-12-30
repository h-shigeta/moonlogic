#lang racket

;; Module language for #lang moonlogic.
;; Racket's built-in numeric `=` is replaced with Moonlogic's infix `=`.
;; The vocabulary core remains a separate ordinary Racket module.

(require (except-in "private/vocabulary-core.rkt" =)
         (rename-in (only-in "private/vocabulary-core.rkt" =)
                    [= moonlogic:infix=]))

(provide (except-out (all-from-out racket) =)
         fn var f. ? @ ! dict make-table pr prn
         (rename-out [moonlogic:infix= =]))
