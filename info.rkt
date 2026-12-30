#lang info

(define collection "moonlogic")
;; Racket package versions omit trailing zero components. Release tag: v0.3.0.
(define version "0.3")
(define pkg-desc "t3-form reader and optional Moonlogic vocabulary for Racket")
(define deps '("base" ("t3" #:version "0.9.3")))
(define license 'MIT)
(define build-deps '("rackunit-lib" "scribble-lib" "racket-doc"))

(define scribblings '(("scribblings/moonlogic.scrbl" (multi-page))))
