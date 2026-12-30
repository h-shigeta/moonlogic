#lang moonlogic

require rackunit

;; `=` refers to Moonlogic's arithmetic macro.
fn (square x)
	= x * x

check-equal? (square 6) 36
var value = 2 + 3 * 4
check-equal? value 14
check-equal? (map (f. x y = x + y) '(1 2) '(3 4)) '(4 6)
check-true (? 1 + 2 * 3 == 7 and 3 > 2)

var person <- (dict [name "Alice"] [score 10])
check-equal? (@ person name) "Alice"
! (@ person score) += 5
check-equal? (@ person score) 15
