#lang racket

(require rackunit moonlogic/vocabulary)

;; Racket's original `=` is still numeric equality.
(check-true (= 2 2))
(check-equal? (infix= 10 + 20 * 3) 70)
(fn (add a b) (infix= a + b))
(check-equal? (add 4 7) 11)
(var value = 10 + 3 * 2)
(check-equal? value 16)
(check-equal? (map (f. x = x + 1) '(2 3 4)) '(3 4 5))
