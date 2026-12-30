#lang moonlogic/syntax-only

;; t3-form syntax with standard Racket identifiers, including numeric `=`.
define (square x)
	* x x

module+ main
	displayln (map square '(1 2 3 4 5))
	displayln (= (square 3) 9)
