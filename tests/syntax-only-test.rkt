#lang moonlogic/syntax-only

require rackunit

define (square x)
	* x x

check-equal? (square 6) 36
check-true (= 2 2)
check-equal? (map add1 '(1 2 3)) '(2 3 4)
