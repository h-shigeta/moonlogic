#lang racket/base

;; Internal compatibility adapter: syntax and diagnostics are provided by t3.
(require (rename-in (only-in t3 read-t3 read-t3-syntax)
                    [read-t3 upstream-read-t3]
                    [read-t3-syntax upstream-read-t3-syntax]))

(provide read-t3
         read-t3-forms
         read-t3-syntax-forms)

;; All entry points return a list of top-level forms, without implicit begin.
(define (read-t3-forms [in (current-input-port)])
  (upstream-read-t3 in))

(define read-t3 read-t3-forms)

(define (read-t3-syntax-forms [in (current-input-port)]
                             #:source [source (object-name in)])
  (upstream-read-t3-syntax in #:source source))
