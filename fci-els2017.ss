#lang at-exp slideshow
(require slideshow
         slideshow/code
         slideshow/code-pict
         slideshow/text
         scheme/gui/base
         slideshow/pict
         pict/color)

#|
First-class Implementations - Lightning presentation at ELS, 2017-04-03

For development, try:
  slideshow --comment-on-slide fci-els2017.ss

NB: Quit with Alt-Q

On demo day, try:
  slideshow --preview --comment --monitor 1 fci-ln2017.ss

Output slides for this document may be found at:
  http://fare.tunes.org/files/cs/fci-ln2017.pdf

This document is based on a chapter of my aborted PhD thesis:
http://fare.tunes.org/files/tmp/phd/thesis.pdf

This document is available under the bugroff license.
  http://www.oocities.org/soho/cafe/5947/bugroff.html
|#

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

(define (integer->roman-numeral n)
  ;; TODO: use the real thing instead of this demo
  (case n
    [(1) "I"]
    [(2) "II"]
    [(3) "III"]
    [(4) "IV"]
    [(5) "V"]
    [(6) "VI"]
    [(7) "VII"]
    [(8) "VIII"]
    [(9) "IX"]
    [(10) "X"]
    [else (error "Can't convert ~a" n)]))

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
		    (display (integer->roman-numeral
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


;;; Slides ;;;

(xlide
 #:title "Meta-Implementation Protocol"
 @bt{Semantics + Reflection = First-Class Implementations}
 @bt{Turn your Lisp into a Meta-Platform}
 ~ ~
 (para #:align 'center @t{François-René Rideau,} @it{TUNES Project})
 ~ ~
 @t{Lightning Talk at the European Lisp Symposium, 2017-04-03}
 @url{http://fare.tunes.org/files/cs/fci-els2017.pdf}
 ~
 @para{@it{Teaser for my 2017-03-21 presentation at Lisp NYC}}
 (comment "\
Hi, I am François-René Rideau, and today I'm here to tell you about

First-class Implementations.
"))

(xlide
 #:title "Basic Intuitions"
 @C{Good programmers can mentally zoom in and out}
 @C{of levels of abstraction}
 ~
 @C{Interesting theorems allow you to change}
 @C{your perspective on existing objects}
 ~
 @C{What if these were not just think-time activities}
 @C{but runtime capabilities of your system?}
 ;; 'next @CB{First-Class Implementations!}
 )

(xlide
 #:title "Semantic Tower"
 @fig[simple-tower-10]
 @comment{
  Let's consider this "semantic tower"...

  What if I told you there is this "one weird trick" that could allow you to
  navigate up and down to inspect what is happening and interact with it,
  *while the program is running*.
 })

(xlide
 #:title "Navigating, not mere debugging"
 @CB{Debugging}
 @para{Local program state only}
 @para{Only recover one level of abstraction}
 @para{One way fixed magic operation}
 ~
 @CB{Navigating}
 @para{Recurse to complete program state}
 @para{Compose to recover any level you like}
 @para{First-class operation both ways})

(xlide
 #:title "Migration"
 @fig[migration-tower]
 @comment{
 })

(xlide
 #:title "When your hammer is Migration..."
 @para{Process Migration}
 @para{Garbage Collection}
 @para{Zero Copy Routing}
 @para{Dynamic Configuration}
 @para{JIT Compilation}
 @para{etc.}
 (comment "
"))

(xlide
 #:title "Semantic Towers need not be linear!"
 @fig[semantic-tower-2 .75]
 @comment{
 })

(xlide
 #:title "New Insights on..."
 @para{Computation Semantics}
 @para{Compilation}
 @para{Semantics-preserving transformations}
 @para{Aspect-Oriented Programming}
 @para{Code Instrumentation}
 @para{Virtualization}
 @para{Computational Reflection}
 @para{Software Architecture}
 @para{Security}
 @comment{
 })

(xlide
 #:title "First-Class Implementations"
 @para{Formalizing Implementations: Categories!} @;Implementation is co-(Abstract Interpretation)}
 @para{Observability: Neglected key concept --- safe points}
 ~
 @para{First-Class Implementations via Protocol Extraction} @; First-class: the opposite of magic}
 @para{Explore the Semantic Tower --- at runtime!} @;First-class safe points (= PCLSRing!)}
 ~
 @para{Principled Reflection: Migration}
 @para{Natural Transformations generalize Instrumentation}
 ~
 @para{Reflective Architecture: 3D Towers}
 @para{Social Implications: Platforms, not Applications})

(xlide
 #:title "Challenge"
 @para{Put the "MIP" in your Lisp}
 ~
 @para{Let's change software architecture!}
 ~
 @C{Thank you}
 ~
 @para{My blog: @it{Houyhnhnm Computing}}
 @url{http://ngnghm.github.io/})
