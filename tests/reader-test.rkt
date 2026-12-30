#lang racket/base

(require rackunit
         "../private/t3-reader.rkt"
         (prefix-in t3: t3))

(define (parse text)
  (read-t3-forms (open-input-string text)))

(define (fails-with code text)
  (check-exn
   (lambda (e)
     (and (exn:fail:read? e)
          (t3:exn:fail:t3? e)
          (eq? (t3:exn:fail:t3-code e) (string->symbol code))))
   (lambda () (parse text))))

;; Basic forms and forest output.
(check-equal? (parse "foo a\n\tbar b\n\tbaz c\n")
              '((foo a (bar b) (baz c))))
(check-equal? (parse "define x 10\n+ x 1\n")
              '((define x 10) (+ x 1)))
(check-equal? (parse "; comment\n\nfoo\n\n\tbar\n")
              '((foo (bar))))
(check-equal? (parse "\n ; ignored comment\nfoo\n")
              '((foo)))
(check-equal? (parse "") '())

;; Nested indentation with missing intermediate depths.
(check-equal? (parse "a\n\tb\n\t\t\tc\n")
              '((a (b ((c))))))
(check-equal? (parse "foo\n\t\t\tbar\n\t\t. x\n")
              '((foo (((bar)) x))))

;; Dot line uses the *parent* at depth-1, not the preceding form.
(check-equal? (parse "foo a b\n\t. c\n")
              '((foo a b c)))
(check-equal? (parse "foo a\n\tbar b\n\t. c\n\tbaz d\n\t. e\n")
              '((foo a (bar b) c (baz d) e)))
(check-equal? (parse "foo a\n\tbar b\n\t\t. c\n\t\t. d\n\t. e\n")
              '((foo a (bar b c d) e)))
(check-equal? (parse "foo\n\tbar\n\t. x\n\t\tbaz\n")
              '((foo (bar) x ((baz)))))

;; Atomic datums can appear in a list, but not as top-level forms.
(check-equal? (parse "foo\n\t. 42 #f \"hello\" 'x ()\n")
              '((foo 42 #f "hello" (quote x) ())))
(check-equal? (parse "foo \"a\tb\" |a\tb| ;\tcomment\n")
              (list (list 'foo "a\tb" (string->symbol "a\tb"))))
(check-equal? (parse "foo 1 #|\tcomment\t|# 2\n")
              '((foo 1 2)))

;; Syntactic errors E001–E006.
(fails-with "E001" "\tfoo\n")
(fails-with "E002" "  foo\n")
(fails-with "E002" "\t foo\n")
(fails-with "E003" "foo\n\t. ; comment only\n")
(fails-with "E003" "foo\n\t.\n")
(fails-with "E004" ". a\n")
(fails-with "E004" "\t. a\n")
(fails-with "E004" "foo\n. b\n")
(fails-with "E005" "foo \"unfinished\n")
(fails-with "E005" "foo (unclosed\n")
(fails-with "E006" "foo\tbar\n")
(fails-with "E006" "foo \t bar\n")

;; Syntax objects must be returned by the reader for #lang integration.
(define syntax-forms
  (read-t3-syntax-forms (open-input-string "foo\n\tbar 1\n")
                        #:source 'sample.t3))
(check-equal? (map syntax->datum syntax-forms) '((foo (bar 1))))
(check-true (syntax? (car syntax-forms)))
(check-equal? (syntax-line (car syntax-forms)) 1)
(check-equal? (syntax-source (car syntax-forms)) 'sample.t3)

;; Both historical adapter names use the public t3 datum reader.
(define integration-source "foo 日本語\n\tbar 42\n\t. baz\n")
(define expected-datums (t3:read-t3 (open-input-string integration-source)))
(check-equal? (read-t3 (open-input-string integration-source)) expected-datums)
(check-equal? (parse integration-source) expected-datums)
(check-equal? (parameterize ([current-input-port (open-input-string integration-source)])
                (read-t3))
              expected-datums)

;; No reconstructed syntax loses positions; compare the public t3 reader's
;; complete source locations, including child wrappers and atomic datums.
(define (syntax-locations stx)
  (cons (list (syntax-source stx)
              (syntax-line stx)
              (syntax-column stx)
              (syntax-position stx)
              (syntax-span stx))
        (let ([children (syntax->list stx)])
          (if children (map syntax-locations children) '()))))
(define adapter-syntax
  (read-t3-syntax-forms (open-input-string integration-source)
                        #:source 'integration.t3))
(define upstream-syntax
  (t3:read-t3-syntax (open-input-string integration-source)
                    #:source 'integration.t3))
(check-equal? (map syntax->datum adapter-syntax) (map syntax->datum upstream-syntax))
(check-equal? (map syntax-locations adapter-syntax)
              (map syntax-locations upstream-syntax))
(define child (cadr (cdr (syntax->list (car adapter-syntax)))))
(check-equal? (syntax-line child) 2)
(check-equal? (syntax-column child) 8)
(check-equal? (syntax-source child) 'integration.t3)

;; Diagnostics keep the source and position instead of reformatting the error.
(check-exn
 (lambda (e)
   (and (t3:exn:fail:t3? e)
        (eq? (t3:exn:fail:t3-code e) 'E006)
        (let ([loc (car (exn:fail:read-srclocs e))])
          (and (eq? (srcloc-source loc) 'error.t3)
               (= (srcloc-line loc) 2)))))
 (lambda ()
   (read-t3-syntax-forms (open-input-string "foo\n\tbar\tbaz\n")
                         #:source 'error.t3)))

(displayln "t3-form reader tests passed")
