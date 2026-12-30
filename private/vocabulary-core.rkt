#lang racket

;; Moonlogic vocabulary
;; Design: less typing, more coding.
;;
;; Syntax:
;;   (fn (name args ...) body ...)
;;   (var name <- racket-expression)
;;   (var name = infix-expression)
;;   (var name1 name2 <- multiple-values-expression)
;;   (f. args ... -> body ...)
;;   (f. args ... = infix-expression)
;;   (= arithmetic-infix-expression)
;;   (? logical-infix-expression)
;;   (@ collection key ...)
;;   (! variable = infix-expression)
;;   (! (@ variable key ...) += infix-expression)
;;   (dict [key value] ...) / (dict #:mutable [key value] ...)
;;   (make-table [columns ...] [values ...] ...)
;;
;; Keys are symbolic/numeric literals by default:
;;   (@ data name)            -> (hash-ref data 'name)
;;   (@ data ,key-name)       -> (hash-ref data key-name)
;;   (@ data user ,key-name)  -> nested access
;;
;; Neither Japanese syntax nor `:` as an alias for `define` is provided.

(require racket/list
         racket/vector
         (for-syntax racket/base
                     racket/list
                     syntax/parse))

(provide fn var f. = ? @ ! dict make-table pr prn)

;; -----------------------------------------------------------------------------
;; Compile-time helpers: infix parsing and symbolic/dynamic keys
;; -----------------------------------------------------------------------------

(begin-for-syntax
  (define (symbol-token? token sym)
    (and (identifier? token) (eq? (syntax-e token) sym)))

  (define (any-symbol-token? token syms)
    (and (identifier? token) (memq (syntax-e token) syms)))

  (define arithmetic-operators '(+ - * / mod))
  (define comparison-operators '(== != < <= > >=))

  ;; Return the position of the rightmost binary operator at this precedence.
  ;; Choosing the rightmost split makes operators of equal precedence left-associative.
  ;; A leading + or -, or one following another operator, is unary instead.
  (define (rightmost-operator terms operators [allow-unary? #f])
    (define n (length terms))
    (for/fold ([found #f]) ([token (in-list terms)] [i (in-naturals)])
      (if (and (> i 0)
               (< i (sub1 n))
               (any-symbol-token? token operators)
               (or (not allow-unary?)
                   (not (and (any-symbol-token? token '(+ -))
                             (any-symbol-token? (list-ref terms (sub1 i))
                                                arithmetic-operators)))))
          i
          found)))

  (define (split-at-operator terms pos)
    (values (take terms pos)
            (list-ref terms pos)
            (drop terms (add1 pos))))

  (define (infix-arithmetic? terms)
    (or (rightmost-operator terms '(+ -) #t)
        (rightmost-operator terms '(* / mod) #t)
        (and (pair? terms) (any-symbol-token? (car terms) '(+ -))
             (pair? (cdr terms)))))

  (define (arithmetic-atom token)
    (define inner (syntax->list token))
    (cond
      ;; Preserve the old escape hatch: (= (% procedure arg ...))
      [(and inner (pair? inner) (symbol-token? (car inner) '%))
       (when (null? (cdr inner))
         (raise-syntax-error '= "expected a Racket application after %" token))
       #`(#,@(cdr inner))]
      ;; Parenthesized infix group: (= (1 + 2) * 3)
      [(and inner (infix-arithmetic? inner)
            (not (any-symbol-token? (car inner) '(= ? @ !))))
       (parse-arithmetic inner token)]
      [else token]))

  (define (parse-arithmetic terms context)
    (when (null? terms)
      (raise-syntax-error '= "expected an arithmetic expression" context))
    (let ([low (rightmost-operator terms '(+ -) #t)]
          [high (rightmost-operator terms '(* / mod) #t)])
      (cond
        [low
         (let-values ([(lhs op rhs) (split-at-operator terms low)])
           (define left (parse-arithmetic lhs context))
           (define right (parse-arithmetic rhs context))
           (case (syntax-e op)
             [(+) #`(+ #,left #,right)]
             [(-) #`(- #,left #,right)]))]
        [high
         (let-values ([(lhs op rhs) (split-at-operator terms high)])
           (define left (parse-arithmetic lhs context))
           (define right (parse-arithmetic rhs context))
           (case (syntax-e op)
             [(*) #`(* #,left #,right)]
             [(/) #`(/ #,left #,right)]
             [(mod) #`(modulo #,left #,right)]))]
        [(and (pair? (cdr terms)) (symbol-token? (car terms) '-))
         #`(- #,(parse-arithmetic (cdr terms) context))]
        [(and (pair? (cdr terms)) (symbol-token? (car terms) '+))
         #`(+ #,(parse-arithmetic (cdr terms) context))]
        [(null? (cdr terms)) (arithmetic-atom (car terms))]
        [else
         (raise-syntax-error '= "expected infix arithmetic (or a single Racket expression)" context)])))

  (define (infix-condition? terms)
    (or (rightmost-operator terms '(or))
        (rightmost-operator terms '(and))
        (rightmost-operator terms comparison-operators)
        (and (pair? terms)
             (any-symbol-token? (car terms)
                                '(not ∀ ∃ for-all for-some)))))

  (define (condition-atom token)
    (define inner (syntax->list token))
    (if (and inner (pair? inner) (infix-condition? inner)
             (not (any-symbol-token? (car inner) '(? = @ !))))
        #`(? #,@inner)
        token))

  (define (parse-condition terms context)
    (when (null? terms)
      (raise-syntax-error '? "expected a logical expression" context))
    (let ([or-pos (rightmost-operator terms '(or))]
          [and-pos (rightmost-operator terms '(and))]
          [compare-pos (rightmost-operator terms comparison-operators)])
      (cond
        [or-pos
         (let-values ([(lhs op rhs) (split-at-operator terms or-pos)])
           #`(or #,(parse-condition lhs context) #,(parse-condition rhs context)))]
        [and-pos
         (let-values ([(lhs op rhs) (split-at-operator terms and-pos)])
           #`(and #,(parse-condition lhs context) #,(parse-condition rhs context)))]
        [(and (pair? (cdr terms)) (symbol-token? (car terms) 'not))
         #`(not #,(parse-condition (cdr terms) context))]
        [compare-pos
         (let-values ([(lhs op rhs) (split-at-operator terms compare-pos)])
           (define left (parse-arithmetic lhs context))
           (define right (parse-arithmetic rhs context))
           (case (syntax-e op)
             [(==) #`(equal? #,left #,right)]
             [(!=) #`(not (equal? #,left #,right))]
             [(<)  #`(< #,left #,right)]
             [(<=) #`(<= #,left #,right)]
             [(>)  #`(> #,left #,right)]
             [(>=) #`(>= #,left #,right)]))]
        [(null? (cdr terms)) (condition-atom (car terms))]
        [else
         (raise-syntax-error '? "expected an infix condition (or a single Racket expression)" context)])))

  ;; Bare keys are quoted literals; ,expr (read as (unquote expr)) is dynamic.
  ;; An explicitly quoted key, such as 'name, is already an expression.
  (define (key-expression key)
    (syntax-parse key
      #:datum-literals (unquote quote)
      [(unquote expression:expr) #'expression]
      [(quote datum) key]
      [_ #`(quote #,key)]))

  (define (expand-reference container keys)
    (for/fold ([value container]) ([key (in-list keys)])
      #`(generic-ref #,value #,(key-expression key))))

  (define (expand-update target updater whole)
    (syntax-parse target
      #:datum-literals (@)
      [(@ root:id key ...+)
       (let ([keys (map key-expression (syntax->list #'(key ...)))])
         #`(set! root
             (recursive-update root (list #,@keys) #,updater)))]
      [root:id
       #`(set! root (#,updater root))]
      [_ (raise-syntax-error '! "expected a variable or (@ variable key ...)" whole target)])))

;; -----------------------------------------------------------------------------
;; Definitions and concise anonymous functions
;; -----------------------------------------------------------------------------

(define-syntax (fn stx)
  (syntax-parse stx
    [(_ (name:id . formals) body:expr ...+)
     #'(define (name . formals) body ...)]))

(define-syntax (var stx)
  (syntax-parse stx
    #:datum-literals (<- =)
    [(_ name:id = term ...+)
     #'(define name (= term ...))]
    [(_ name:id <- value:expr)
     #'(define name value)]
    [(_ first:id second:id rest:id ... <- producer:expr)
     #'(define-values (first second rest ...) producer)]))

(define-syntax (f. stx)
  (syntax-parse stx
    #:datum-literals (-> =)
    [(_ arg:id ... -> body:expr ...+)
     #'(lambda (arg ...) body ...)]
    [(_ arg:id ... = term ...+)
     #'(lambda (arg ...) (= term ...))]))

;; -----------------------------------------------------------------------------
;; Arithmetic / logical expressions
;; -----------------------------------------------------------------------------

(define-syntax (= stx)
  (syntax-parse stx
    [(_ term ...+)
     (parse-arithmetic (syntax->list #'(term ...)) stx)]))

(define-syntax (? stx)
  (syntax-parse stx
    #:datum-literals (∀ ∃ ∈ for-all for-some in)
    [(_ ∀ element:id ∈ collection:expr (predicate ...+))
     #'(andmap (lambda (element) (? predicate ...)) collection)]
    [(_ ∃ element:id ∈ collection:expr (predicate ...+))
     #'(ormap (lambda (element) (? predicate ...)) collection)]
    [(_ for-all element:id in collection:expr (predicate ...+))
     #'(andmap (lambda (element) (? predicate ...)) collection)]
    [(_ for-some element:id in collection:expr (predicate ...+))
     #'(ormap (lambda (element) (? predicate ...)) collection)]
    [(_ term ...+)
     (parse-condition (syntax->list #'(term ...)) stx)]))

;; -----------------------------------------------------------------------------
;; Collections: immutable by default; #:mutable enables mutable row/dict hashes
;; -----------------------------------------------------------------------------

(define-syntax (dict stx)
  (syntax-parse stx
    [(_ #:mutable [key value:expr] ...)
     (with-syntax ([(key-expr ...)
                    (map key-expression (syntax->list #'(key ...)))])
       #'(make-hash (list (cons key-expr value) ...)))]
    [(_ [key value:expr] ...)
     (with-syntax ([(key-expr ...)
                    (map key-expression (syntax->list #'(key ...)))])
       #'(make-immutable-hash (list (cons key-expr value) ...)))]))

(define (make-table-row columns values mutable?)
  (unless (equal? (length columns) (length values))
    (raise-arguments-error
     'make-table
     "column count does not match row width"
     "columns" columns
     "values" values))
  (let ([pairs (map cons columns values)])
    (if mutable? (make-hash pairs) (make-immutable-hash pairs))))

(define-syntax (make-table stx)
  (syntax-parse stx
    [(_ #:mutable [column:id ...] [value:expr ...] ...)
     #'(list (make-table-row '(column ...) (list value ...) #t) ...)]
    [(_ [column:id ...] [value:expr ...] ...)
     #'(list (make-table-row '(column ...) (list value ...) #f) ...)]))

(define (generic-ref container key)
  (cond
    [(list? container) (list-ref container key)]
    [(vector? container) (vector-ref container key)]
    [(hash? container) (hash-ref container key)]
    [(procedure? container) (container key)]
    [else (raise-argument-error 'generic-ref
                                "(or/c list? vector? hash? procedure?)"
                                container)]))

;; Functional (copy-on-write) setter. Even mutable hashes/vectors are copied so
;; that ! has the same semantics regardless of the container's mutable status.
(define (generic-set container key value)
  (cond
    [(list? container) (list-set container key value)]
    [(vector? container)
     (let ([new-vector (vector-copy container)])
       (vector-set! new-vector key value)
       (if (immutable? container)
           (vector->immutable-vector new-vector)
           new-vector))]
    [(hash? container)
     (if (immutable? container)
         (hash-set container key value)
         (let ([new-hash (hash-copy container)])
           (hash-set! new-hash key value)
           new-hash))]
    [else (raise-argument-error 'generic-set
                                "(or/c list? vector? hash?)"
                                container)]))

(define (recursive-update container keys transform)
  (if (null? keys)
      (transform container)
      (let* ([key (car keys)]
             [item (generic-ref container key)]
             [new-item (recursive-update item (cdr keys) transform)])
        (generic-set container key new-item))))

(define-syntax (@ stx)
  (syntax-parse stx
    [(_ container:expr key ...+)
     (expand-reference #'container (syntax->list #'(key ...)))]))

(define-syntax (! stx)
  (syntax-parse stx
    #:datum-literals (= <- ← += -= *= /=)
    [(_ target = term ...+)
     (expand-update #'target #'(lambda (old) (= term ...)) stx)]
    [(_ target += term ...+)
     (expand-update #'target #'(lambda (old) (+ old (= term ...))) stx)]
    [(_ target -= term ...+)
     (expand-update #'target #'(lambda (old) (- old (= term ...))) stx)]
    [(_ target *= term ...+)
     (expand-update #'target #'(lambda (old) (* old (= term ...))) stx)]
    [(_ target /= term ...+)
     (expand-update #'target #'(lambda (old) (/ old (= term ...))) stx)]
    [(_ target <- value:expr)
     (expand-update #'target #'(lambda (old) value) stx)]
    [(_ target ← value:expr)
     (expand-update #'target #'(lambda (old) value) stx)]
    [(_ target value:expr)
     (expand-update #'target #'(lambda (old) value) stx)]))

;; -----------------------------------------------------------------------------
;; Small Arc-style printing helpers
;; -----------------------------------------------------------------------------

(define (pr . values)
  (for ([value (in-list values)]) (display value))
  (void))

(define (prn . values)
  (apply pr values)
  (newline)
  (void))

;; -----------------------------------------------------------------------------
;; Run `raco test vocabulary.rkt` for a smoke test.
;; -----------------------------------------------------------------------------

(module+ test
  (require rackunit)

  (check-equal? (= 10 + 20 * 3) 70)
  (check-equal? (= 10 - 3 - 2) 5)
  (check-equal? (= 20 * 6 mod 4) 0)
  (check-equal? (= 10 / 2 / 5) 1)
  (check-equal? (= (10 + 2) * 3) 36)
  (check-equal? (= - 2 * 3) -6)
  (check-true (? 1 + 2 * 3 == 7 and 4 > 2))
  (check-true (? not 1 > 2))
  (check-true (? ∀ x ∈ '(2 4 6) (x mod 2 == 0)))
  (check-true (? ∃ x ∈ '(1 3 4) (x > 3)))

  (fn (add x y) (= x + y))
  (check-equal? (add 5 6) 11)
  (var name <- "hoge")
  (check-equal? name "hoge")
  (var a = 4 + 5 * 2)
  (check-equal? a 14)
  (var x y <- (values 10 20))
  (check-equal? (list x y) '(10 20))
  (check-equal? (map (f. x y = x + y) '(1 2 3) '(4 5 6)) '(5 7 9))

  (var user <- (dict [name "Alice"] [score 10]))
  (check-true (immutable? user))
  (check-equal? (@ user name) "Alice")
  (var key-name <- 'score)
  (check-equal? (@ user ,key-name) 10)
  (! (@ user score) += 5)
  (check-equal? (@ user score) 15)
  (check-true (immutable? user))

  (var original <- (dict #:mutable [score 3]))
  (var changed <- original)
  (! (@ changed score) += 7)
  (check-equal? (@ original score) 3) ; no alias mutation
  (check-equal? (@ changed score) 10)

  (var nested <- (dict [user (dict [score 10])]))
  (! (@ nested user score) *= 2)
  (check-equal? (@ nested user score) 20)

  (var tbl <- (make-table [id name] [1 "Alice"] [2 "Bob"]))
  (check-equal? (@ tbl 0 name) "Alice")
  (! (@ tbl 1 name) <- "Carol")
  (check-equal? (@ tbl 1 name) "Carol")
  (check-true (immutable? (@ tbl 1)))
  (var mtbl <- (make-table #:mutable [id score] [1 9]))
  (check-false (immutable? (@ mtbl 0)))
  (check-exn exn:fail? (lambda () (make-table [a b] [1]))))
