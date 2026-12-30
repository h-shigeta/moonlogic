#lang racket/base

;; The complete vocabulary with its original identifier names,
;; including `=`. Import it selectively in a #lang racket module,
;; because #lang racket already supplies its own numeric `=`.

(require (except-in "../private/vocabulary-core.rkt" =)
         (rename-in (only-in "../private/vocabulary-core.rkt" =)
                    [= moonlogic:infix=]))

(provide fn var f. ? @ ! dict make-table pr prn
         (rename-out [moonlogic:infix= =]))
