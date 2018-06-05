#lang at-exp racket

(provide
 xlide
 title-style
 L C CB ~ thinsp url fig)

(require slideshow
         slideshow/code
         slideshow/code-pict
         slideshow/text
         scheme/gui/base
         slideshow/pict
         pict/color)

(set-margin! 0)

;;; Definitions

(define (color-named name) (send the-color-database find-color name))
(define *blue* (color-named "blue"))
(define *red* (color-named "red"))
(define ~ @t{     })
(define (title-style x) (text x (cons 'bold 'default) 34))
(define (url x) (colorize (tt x) *blue*))
(define (L . x) x)
(define (C . x) (para #:align 'center x))
(define (CB . x) (C (apply bt x)))
(define (xlide #:title (title "") . body)
  (apply slide #:title (title-style title) body))

;; Convert one digit to a roman numeral, given strings for one unit, five units and ten units.
(define (roman-numeral<-digit digit i v x)
  (case digit
    [(0) ""]
    [(1) i]
    [(2) (string-append i i)]
    [(3) (string-append i i i)]
    [(4) (string-append i v)]
    [(5) v]
    [(6) (string-append v i)]
    [(7) (string-append v i i)]
    [(8) (string-append v i i i)]
    [(9) (string-append i x)]
    [else (error "incorrect digit ~a" digit)]))

(define (roman-numeral<-integer n)
  ;; NB: works for integer from 1 to 3999
  (when (or (not (integer? n)) (< n 1) (> n 3999))
    (error "I cannot convert ~s to a roman numeral" n))
  (let* ((units (modulo n 10))
         (n/10 (/ (- n units) 10))
         (tens (modulo n/10 10))
         (n/100 (/ (- n/10 tens) 10))
         (hundreds (modulo n/100 10))
         (thousands (/ (- n/100 hundreds) 10)))
    (string-append
     (roman-numeral<-digit thousands "M" "" "")
     (roman-numeral<-digit hundreds "C" "D" "M")
     (roman-numeral<-digit tens "X" "L" "C")
     (roman-numeral<-digit units "I" "V" "X"))))

(define (LaTeX-name x)
  "LaTeX name for a symbol"
  (call-with-output-string
   (λ (out)
     (call-with-input-string
      (symbol->string x)
      (λ (in)
	(letrec
	    ((loop
	      (λ (upcase-next?)
		(let ((c (peek-char in)))
		  (cond
		   ((eof-object? c))
		   ((char-alphabetic? c)
		    (read-char in)
		    (display ((if upcase-next? char-upcase char-downcase) c) out)
		    (loop #f))
		   ((char-numeric? c)
		    (display #\x out)
		    (display (roman-numeral<-integer
			      (string->number
			       (bytes->string/latin-1
				(first
				 (regexp-match #rx"^[0-9]+" in)))))
			     out)
		    (loop #f))
		   (else
		    (read-char in)
		    (loop #t)))))))
	  (loop #f)))))))

(define-syntax (fig stx)
  (syntax-case stx ()
    [(_ id)
     #`(figure '#,(syntax->datum #'id))]
    [(_ id args...)
     #`(figure '#,(syntax->datum #'id) args...)]))

(define (figure name . args)
  (let ((b (bitmap (string-append "build/fig-" (LaTeX-name name) ".png"))))
    (scale b (* 0.333333333333333 (if (empty? args) 1 (first args))))))

(set-margin! 0)

(define (thinsp) " ")
