#lang moonlogic

;; Indentation below uses literal TAB characters.
fn (square x)
	= x * x

var values <- '(1 2 3 4 5)
var result <- (map square values)

module+ main
	prn result
	prn (map (f. x = x + 10) values)
