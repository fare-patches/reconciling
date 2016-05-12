#lang at-exp slideshow
#|
First-class Implementations - presentation at BostonHaskell, 2018-05-18

TODO:
* get help on displaying figures (while preserving the same scale?)
* send resume, etc., for BostonHaskell announce
* contact BH organizer regarding output device
* order proper adapter for external monitor display

For development, try:
  slideshow --comment-on-slide fci-bh2016.ss

NB: Quit with Alt-Q

On demo day, try:
  slideshow --preview --comment --monitor 1 fci-bh2016.ss

Output slides for this document may be found at:
  http://fare.tunes.org/files/computing/fci-bh2016.pdf

This document is based on a chapter of my aborted PhD thesis:
http://fare.tunes.org/files/tmp/phd/thesis.pdf

This document is available under the bugroff license.
  http://www.oocities.org/soho/cafe/5947/bugroff.html
|#

(set-margin! 0)

;(require scheme/runtime-path)
;(define-runtime-path sad-bg-path "sadbg.png")
;(define sad-background (bitmap sad-bg-path))

(require scheme/gui/base
         slideshow/pict
         unstable/gui/pict)

;;; Definitions ;;;

(define (color-named name) (send the-color-database find-color name))
(define *blue* (color-named "blue"))
(define *red* (color-named "red"))

(define ~ @t{     })

(define (title-style x) (text x (cons 'bold 'default) 34))
(define (bit x) (text x (cons 'bold (cons 'italic 'default)) 30))

(define (spacing* l (space ~))
  (cond
    ((null? l) l)
    ((pair? l) (append (list space)
                       (if (pair? (car l)) (car l) (list (car l)))
                       (spacing* (cdr l))))
    (else (error 'spacing*))))

(define (spacing l) (cdr (spacing* l)))

(define (url x) (colorize (tt x) *blue*))
(define (L . x) x)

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

(define (do-output-LaTeX-name x out)
  "do output a LaTeX name for a symbol"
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
       (loop #f)))))

(define (LaTeX-name x)
  "do output a LaTeX name for a symbol"
  (if (symbol? x)
      (call-with-output-string (λ (s) (do-output-LaTeX-name x s)))
      x))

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
 #:title "First-class Implementations"
 ;; TODO: make runtime both bold AND italic.
 @bt{Turtling down Runtime Meta-levels}
 ~ ~
 (para #:align 'center @t{François-René Rideau,} @it{TUNES Project})
 ~ ~
 @t{BostonHaskell, 2016-05-18}
 @url{http://fare.tunes.org/files/computing/fci-bh2016.pdf}

 (comment "\
Hi, I am François-René Rideau, and today I'm here to tell you about

First-class Implementations.
"))

(xlide
 #:title "The Take Home Points"
 @para{Implementation is co-(Abstract Interpretation)}
 @para{Safe points are a key concept}
 ~
 @para{First-class: the opposite of magic}
 @para{PCLSRing for the people!}
 ~
 @para{Runtime meta-programming is a great tool}
 @para{My hammer is meta-level migration})

(xlide
 #:title "Plan"
 @para{Implementation: Formalizing the notion}
 ~
 ~
 @para{First-class Implementation protocol}
 ~
 ~
 @para{Runtime meta-programming architecture}
 ~)

(xlide
 #:title "This Talk"
 @para{Salvaged from my aborted 1999 PhD thesis:}
 (para #:align 'center @it{The Semantics of Reflective Systems})
 ~
 @para{Cousot at ENS was teaching Abstract Interpretation}
 @para{All I was interested was the opposite direction:}
 @para[#:align 'center]{Concrete Implementation})

(xlide
 (title-style "I. Formalizing the notion of Implementation")
 (comment "\
First, let's formalize what it means to be an implementation.

And for a good starting point, let's pick something familiar, Abstract Interpretation.
"))

(xlide
 #:title "Abstract Interpretation"
 @fig[implementation-2]
 (comment "\
Abstract Interpretation is basically a functor \
from a concrete computing system C to an abstract computing system A. \
Functor basically means that it preserves the structure of computation. \
For the sake of abstract interpretation, this structure is usually described \
in terms of denotational semantics.

In practice, C is a computing system for humans to program in; \
it can express arbitrary computations. \
A is an \"abstraction\" of it, mapping each program to a \"type\" \
that summarizes some of its properties. \
Indeed, any abstract interpretation is isomorphic to a static type system, \
though not necessarily with a type system you'd use to annotate programs by hand. \
The abstract interpretation is necessarily forgetful, losing information \
and blurring some distinctions considered irrelevant or too hard to compute \
so that it may be computable in finite time and yield useful analyses \
based on which to analyse and transform a program.

Notice I the arrow is dashed. \
That's because I haven't specified yet exactly what it means \
and it might not be an actual homomorphism in the category being considered. \
For instance, if you consider a type analysis of \
a programming language with a dynamic semantics defined without types, \
the analysis might be functorial on the _subset_ of well-typed programs, \
but not when you consider the larger set of programs including those that have static type errors. \
In other words, it's a _partial function_.

Concrete Implementation is something completely different.
 "))

(xlide
 #:title "Concrete Implementation"
 @fig[implementation-2]
 (comment "\
It's actually the very same diagram. \
But looking at it in a very different way, with very different applications.

Here, the _abstract_ system is usually the computing system for humans to program in; \
the concrete system is a lower-level system such as a virtual machine, \
or whatever the CPU architecture and operating system provide.

A concrete implementation is also written as an arrow from C to A, and not the other way around, \
because it is still the direction that is deterministic and functorial: \
for every abstract computation state a, there may be many potential corresponding \
concrete computation states c; \
but for every concrete computation state c, \
there is (at most) one abstraction computation state a that corresponds to it.

And there again, it's a dashed line, because this functor is also a _partial function_, \
defined only on a subset of the states in C. \
Not all states of the concrete machine make sense in terms of the abstract machine.
"))

(xlide
 #:title "Concrete Implementation vs Abstract Interpretation"
 @para{Operational Semantics vs Denotational Semantics}
 @para{Dynamic (Runtime) vs Static (Compile-time)}
 ~
 @para{Downward (concrete) vs Upward (abstract)}
 @para{Co-functorial vs Functorial}
 @para{Noisy vs lossy}
 @para{Non-deterministic vs deterministic}
 (comment "\
There are two main differences between \
Concrete Implementation vs Abstract Interpretation, \
each with many aspects.

First, Concrete Implementation is interested in capturing \
the complete dynamic semantics of the programming language at runtime, \
not just an approximate static semantics. \
For that, we will focus on the Operational Semantics of programs, \
including such runtime data as control stacks and data heaps, \
maybe even addresses and pointer values; \
we won't be satisfied with type approximations or Denotational Semantics.

Second, even though these arrows obey the same rules as for Abstract Interpretation, \
we're typically exploring them downward, the direction opposite to where the arrow is pointing, \
to where it's functorial, to where \
it's deterministic, simple, simplifying things and losing information. \
Instead, we're going to add a lot of noisy information that matters to implementations \
but not to abstract semantics.
"))

(xlide
 #:title "Categories"
 @fig[functor-in-category]
 (comment "
 points and arrows.

 under: category it's in
 over: name of the function,
   or abstraction thereof (observable effect)
"))

(xlide
 #:title "Partial Functions"
 @para{@fig[implementation-4]}
 (comment "
"))

(xlide
 #:title "Deduction"
 @fig[implementation-3]
 (comment "
"))

(xlide
 #:title "Operational Semantics"
 @fig[operational-semantics]
 (comment "
 points and arrows.

 para{TODO: diagram  e: s --> s' in S}
 @para{s, s': states}
 @para{S: category or subset thereof}
 @para{e: observable effects (an abstract interpretation)})
"))

(xlide
 #:title "Soundness"
 @para{TODO: diagram  e: s --> s' in S}
 @para{s, s': states}
 @para{S: category or subset thereof}
 @para{e: observable effects (an abstract interpretation)})



(xlide
 #:title "The Challenge"
 'next
 @para{Put it in your development platform}
 ~
 @para{Platform: merge PL, IDE and OS}
 ~
 @para{Factor your software into meta-levels}
 ~
 @para{See my blog:}
 @url{http://ngnghm.github.io/})

(xlide
 #:title "The Meta-Story"
 'next
 @para{Not just a technical feature:}
 @para{A change of point of view on software})
