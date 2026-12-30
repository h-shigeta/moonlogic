#lang racket
(require moonlogic/vocabulary)

;; The normal numeric `=` is preserved in #lang racket.
(fn (square x) (infix= x * x))
(var squares <- (map square '(1 2 3 4 5)))

(module+ main
  (prn squares)
  (prn (= 4 4)))
