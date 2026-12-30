#lang s-exp syntax/module-reader

moonlogic

#:read read-body
#:read-syntax read-syntax-body
#:whole-body-readers? #t

(require "../private/t3-reader.rkt")

(define (read-body in)
  (read-t3-forms in))

(define (read-syntax-body source in)
  (read-t3-syntax-forms in #:source source))
