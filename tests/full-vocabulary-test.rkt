#lang racket

(require rackunit
         (rename-in (only-in moonlogic/vocabulary/full =) [= ml:=]))

;; This offers the original infix macro under a nonconflicting name.
(check-true (= 10 10))
(check-equal? (ml:= 2 + 3 * 4) 14)
