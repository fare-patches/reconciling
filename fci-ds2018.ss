#lang at-exp slideshow
(require slideshow
         slideshow/code
         slideshow/code-pict
         slideshow/text
         scheme/gui/base
         slideshow/pict
         pict/color
         "presentation.rkt")

#|
First-class Implementations,
or: Climbing Up the Semantic Tower — At Runtime

Presentation at DeepSpec Summer School, 2018-07-23

For development, try:
  slideshow --comment-on-slide fci-ds2018.ss

NB: Quit with Alt-Q

On demo day, try:
  slideshow --preview --comment --monitor 1 fci-lc2018.ss
On stumpwm, you can go to Frame 1 (fnext, C-t o),
pull the presentation window (pull, C-t C-6 or such),
then go back to Frame 0 (C-t o),
pull the preview (C-t C-5 or such) and comment (C-t C-7 or such),
and use split view (C-t s, which can later be cancelled with C-t Q).

Output slides for this document may be found at:
  http://fare.tunes.org/files/cs/fci-lc2018.pdf

This document is based on a chapter of my aborted PhD thesis:
http://fare.tunes.org/files/tmp/phd/thesis.pdf

This document is available under the bugroff license.
  http://www.oocities.org/soho/cafe/5947/bugroff.html
|#

(xlide
 #:title "First-Class Implementations"
 @bt{Climbing Up the Semantic Tower — At Runtime}
 ~
 (para #:align 'center @t{François-René Rideau,} @it{TUNES Project})
 ~ ~
 @t{DeepSpec Summer School, 2018-07-23}
 @url{http://fare.tunes.org/files/cs/fci-ds2018.pdf}
 ~
 @para{@it{Based on my PhD thesis (completed in 2017, not defended)}
       @para{Also showed at OBT 2018, LambdaConf 2018}}
 (comment "\
Hi, I am François-René Rideau, and today I'm here to tell you about

First-class Implementations.
"))

(xlide
 (title-style "I. Implementations"))

(xlide
 (title-style "I.1 A Universal Framework"))

(xlide
 #:title "You want a program"
 @fig[simple-tower-1])

(xlide
 #:title "You have a PC"
 @fig[simple-tower-2])

(xlide
 #:title "You write an implementation"
 @fig[simple-tower-3])

(xlide
 #:title "In the best possible language"
 @fig[simple-tower-4]
 @comment{But that's not what the machine provides})

(xlide
 #:title "The language itself has an implementation"
 @fig[simple-tower-5])

(xlide
 #:title "Specific dialects, implementations, versions..."
 @fig[simple-tower-6])

(xlide
 #:title "Compiling is hard, use an IR..."
 @fig[simple-tower-7])

(xlide
 #:title "Programming is hard, use a DSL..."
 @fig[simple-tower-8])

(xlide
 #:title "What do you mean, x86?"
 @fig[simple-tower-9])

(xlide
 #:title "There is no bottom!"
 @fig[simple-tower-10])

(xlide
 #:title "Always finer divisions"
 @fig[simple-tower-10])

(xlide
 #:title "Existing Semantic Formalisms to Unify"
 @para{Operational Semantics (Small Step)}
 @para{Operational Semantics (Big Step)}
 @para{Labeled Transition Systems}
 @para{Term Rewriting, Rewrite Logic}
 @para{Modal Logic, Hoare Logic, Refinement}
 @para{Partial Order}
 @para{Abstract State Machines}
 @para{Denotational Semantics reducing to the above}
 @para{Denotational Semantics with equational theory})

(xlide
 #:title "Category Theory"
 @para{Universal: graphs, preorders, labeled transitions...}
 @para{Simple core: nodes, arrows, structure preservation}
 @para{Unlimited abstraction: always higher categories}
 ~
 @para{Structural theorems "for free"}
 @para{Types, Curry-Howard Isomorphism}
 @para{Seeking the essential: no incidental punning}) ; caracterize category theory

(xlide
 #:title "Computation as Categories"
 @para{@para{Nodes: states of the computation}
       @para{Arrows: transitions between states, traces}}
 @fig[partiality]
 ~
 @para{Figure conventions:
 @para{- Computation progresses left to right}
 @para{- Effect label above, category (subset) below}
 @para{- Dotted lines for partiality and other effects}}
 (comment "
 points and arrows.

 x, y, z: states
 S: category or subset thereof
 S_e: subset of category with some effects
 f: an effect (or an abstract interpretation thereof)})

 phase space, trajectory
"))

(xlide
 #:title "(Abstract) Interpretation"
 @fig[implementation-1]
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
 #:title "(Concrete) Implementation"
 @fig[implementation-1]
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
 (title-style "I.2 Properties of Implementations")
 (comment "\
"))

(xlide
 #:title "Soundness"
 @fig[soundness]
 (comment "
"))

(xlide
 #:title "Totality"
 @fig[totality]
 (comment "
"))

(xlide
 #:title "Completeness"
 @fig[strong-realizability]
 (comment "
"))

(xlide
 #:title "Liveness"
 @fig[liveness]
 (comment "
"))

(xlide
 #:title "Observability (aka PCLSRing)"
 @fig[observability]
 ~
 (comment "
"))

(xlide
 #:title "Observability (aka PCLSRing)"
 @fig[observability-2]
 @para[#:align 'center]{... not composable!}
 (comment "
"))

(xlide
 #:title "Observability + Completeness"
 @fig[observability-3]
 @para[#:align 'center]{Composable!}
 (comment "
"))


(xlide
 (title-style "II. First-class Implementations")
 (comment "\
Now that we have identified what we mean by 'Implementation', \
and the need for some of its properties to be exposed to programmers, \
let's propose a simple protocol based on this notion and its properties.
"))

(xlide
 (title-style "II.1 Protocol Extraction"))

(xlide
 #:title "Protocol: Categories (in Agda)"
 ;; ⇢ s ⤑ s ⇢ s ⟿ s ⇝ s ⇾ s ⟶ s → s ⇒ s ⟹ s ⇨ s ➡ s ⮕ s 🡒 s ⇛ s ⇀ s
 @code[
record Category … : Set … where …
\ \ field
\ \ \ \ Obj : Set …
\ \ \ \ _⇒_ : Rel Obj …
\ \ \ \ id  : ∀ {A} → (A ⇒ A)
\ \ \ \ _∘_ : ∀ {A B C} → (B ⇒ C) → (A ⇒ B) → (A ⇒ C)
\ \ …
]
 @para[#:align 'left]{Showing fields with computational content}
 @para[#:align 'left]{Many more fields for logical specification})

(xlide
 #:title "Protocol: Categories (in Haskell)"
 ;; ⇢ s ⤑ s ⇢ s ⟿ s ⇝ s ⇾ s ⟶ s → s ⇒ s ⟹ s ⇨ s ➡ s ⮕ s 🡒 s ⇛ s ⇀ s  s ⤏ s
 @code[
 class Cat s where
 \  type Arr s :: *
 \  dom :: (Arr s) ⟶ s
 \  cod :: (Arr s) ⟶ s
 \  idArr :: s ⟶ (Arr s)
 \  composeArr :: (Arr s) ⟶ (Arr s) ⤏ (Arr s)]
 ~
 @para[#:align 'left]{Pure total functions: @tt{⟶}}
 @para[#:align 'left]{Effectful functions: @tt{⤏} (partial, non-det…)}
 @comment{partial non-deterministic functions, a.k.a relations, but with a functional notation})

(xlide
 #:title "Protocol: Operational Semantics"
 @code[
class (Cat s) ⇒ OpSem s where
\  run :: s ⤏ Arr s
\  done :: s ⟶ Bool
\  advance :: s ⤏ Arr s
\  eval :: s ⤏ Arr s]
 ~ ~)

(xlide
 #:title "Protocol: Implementation"
 @code[
    class Impl a c where
    \ \ interpret :: c ⤏ a
    \ \ interpretArr :: (Arr c) ⤏ (Arr a)]
 ~
 @para{So far, a (partial) functor from @tt{c} to @tt{a}}
 @para{Arr = pirate sound = functorial map})

(xlide
 #:title "Protocol: Totality"
 @fig[totality]
 ~
 @code[implement :: a ⤏ c])

(xlide
 #:title "Protocol: Completeness"
 @fig[strong-realizability]
 ~
 @code[implementArr :: c ⟶ (Arr a) ⤏ (Arr c)\ \ \ \ ]
 @code[\ 
       \ 
       \ 
 ]
 (comment "
"))

(xlide
 #:title "Protocol: Completeness (with Dependent Types)"
 @fig[strong-realizability]
 ~
 @code[implementArr :: c ⟶ (Arr a) ⤏ (Arr c)\ \ \ \ ]
 @code[implement⇒ : ∀ (c : C.o) {a a\' : A.o}
  (f : C.⇒ a a\') {Φ.o c a} → ∃\(λ {c\' : C.o} →
  ∃\(λ (g : C.⇒ c c\') → Φ.⇒ g f\)\)
]
 (comment "
"))

(xlide
 #:title "Protocol: Liveness"
 @fig[liveness]
 ~
 @code[advanceInterpretation :: c ⤏ Arr c]
 (comment "
"))

(xlide
 #:title "Protocol: Observability (PCLSRing)"
 @fig[observability]
 ~
 @code[safePoint :: c ⤏ Arr c]
 @code[safeArrow :: Arr c ⤏ Arr c]
 (comment "
In some cases, could return c.
"))

(xlide
 (title-style "II.2 The Semantic Tower"))

(xlide
 #:title "Compilation (1)"
 @fig[compilation-1]
 ~
 ~
 @code[implement :: (Impl a c) ⇒ a ⤏ c]
 (comment "
"))

(xlide
 #:title "Compilation (2)"
 @fig[compilation-2]
 ~
 @code[
interpret :: (Impl a s) ⇒ s ⤏ a
implement :: (Impl a c) ⇒ a ⤏ c]
 (comment "
"))

(xlide
 #:title "Compilation (3)"
 @fig[compilation-3]
 @code[
u :: OpSem -- specify up to what rewrites
interpret :: (Impl u s) ⇒ s ⤏ u
implement :: (Impl u c) ⇒ u ⤏ c]
 (comment "
"))

(xlide
 #:title "Static Type Systems"
 @fig[abstract-interpretation]
 ~
 @para{Subject reduction: @it{T} contains no exomorphisms}
 (comment "
"))

(xlide
 #:title "Semantic Tower"
 @fig[semantic-tower]
 (comment "
"))

(xlide
 #:title "The Tower is not Linear"
 @fig[semantic-tower-2 .75]
 (comment "
"))

(xlide
 (title-style "III. Applications")
 (comment "\
What do the previous primitives enable us to easily do that was otherwise difficult?
"))

(xlide
 (title-style "III.1 Reconciling Reflection and Semantics"))

(xlide
 #:title "More reinterpretations..."
 @para{Aspect-Oriented Programming}
 @comment{
   AOP is, given a specification of a program with multiple aspect,
   "weaving" a program that co-implements all these aspects.
   It can be seen a constraint logic meta-programming.
 }
 @para{Erlang-style Fault Tolerance}
 @comment{
   Erlang achieves Fault Tolerance by insisting that any thread can be interrupted and restarted
   at any time.
   This is possible because in Erlang, the VM ensures that interrupted threads are always
   at a safe point with respect to any system-defined shared state,
   and there is no user-defined shared state.
   To achieve the same thing outside Erlang, you need to be able to define safe-points for your
   shared state *at all levels of abstraction*.
   i.e. all semantic layers much provide Observability, including user-defined layers.
 }
 @para{Developing, Refactoring}
 @para{Migration: Mobility, GC, JIT, Zero Copy, Reconfig...}
 @para{Dynamic Control: implicit IO, virtualization...}
 @para{Reflective Towers: Turtles all the way down...}
 @para{Interaction: Operating System Shell, IDE, ...}
 @para{Architecture: Meta-Objects, not reducible to libraries})

(xlide
 #:title "Fruitful change in Perspective"
 @para{Correctness}
 @para{Composability}
 @para{Runtime Optimization}
 @para{Retroactive Features}
 @para{Predictable Cost-Reduction}
 (comment "
"))

(xlide
 #:title "Requirement: Full Abstraction"
 @para{Computations have a clear opaque bottom:}
 @para{- It's perfectly clear what the bottom is}
 @para{- The bottom is totally opaque}
 ~
 @para{Indeed, what's below can change at runtime!}
 @para{Alternatively, include what's "below" in the spec}
 @para{Needed: explicit language or system support}
 (comment "
"))

(xlide
 (title-style "III.2 Natural Transformations of Implementations"))

(xlide
 #:title "Instrumentation"
 @para{Tracing, Logging, Stepping, Profiling}
 @para{Omniscient debugging, Comparative Debugging}
 @para{Code and Data Coverage}
 @para{Resource Accounting, Access Control}
 @para{Parallelization, Optimistic Evaluation}
 @para{Orthogonal persistence}
 @para{Virtualization}
 @para{Optimizations}
 (comment "
"))

(xlide
 #:title "Natural Transformation"
 @para{Twist: @it{dual} of nat. transf. on @it{dual} of (partial) funct.}
 @para{Adjunction: forget details added by the instrumentation}
 ~
 @para{Automatic Instrumentation}
 @para{Universal transformations}
 @para{Composable transformations}
 @para{Amenable to formal reasoning}
 ~
 @para{Open problem, but promiseful approach}
 (comment "
Example: system with one node and infinite loop
The trace counts the number of times we went through the loop,
and distinguishes nodes by count; but they all map to the same node.
"))

(xlide
 (title-style "Conclusion"))

(xlide
 #:title "Common Theme"
 @para{Programming in the Large, not in the Small}
 ~
 @para{Software Architecture that Scales}
 ~
 @para{Semantics matter}
 ~
 @para{Dimensions of Modularity beyond the usual})

(xlide
 #:title "The Take Home Points"
 @para{@para{Reason about Implementations: Category Theory!}
 @para{Observability: Key neglected concept --- safe points}}
 ~
 @para{@para{Practical Protocol Extraction: First-Class Impl.}
 @para{Explore the Semantic Tower --- at runtime!}} @;First-class safe points (= PCLSRing!)}
 ~
 @para{@para{Principled Applications: Migration, etc.}
 @para{Natural Transformations generalize Instrumentation}}
 ~
 @para{@para{Runtime Reflection @it{and}@thinsp[] Static Semantics}
 @para{Price: Full Abstraction, Observability, Interpretation}})

(xlide
 #:title "Challenge"
 @para{Put First-class Implementations in your platform}
 @comment{Platform: App, DSL, GPL, IDE, Distributed System, OS...}
 ~
 @para{Factor your software into meta-levels}
 ~
 @para{Develop Generic Tooling, Reflective Architecture}
 ~
 @para[#:align 'center]{Enjoy simplification, robustness, security})

(xlide
 #:title "The Meta-Story"
 @para{My contribution is mostly not technical.}
 @para{It is more ambitious:}
 'next
 @para[#:align 'center]{@it{A change of point of view about computing}}
 ~
 @para{@para{My thesis (undefended): @url{https://bit.ly/FarePhD}}
       @para{My blog: @url{https://ngnghm.github.io/}}
       @para{Ancient: @url{https://tunes.org/}}}
 ~
 @para{@para{@it{Legicash} is hiring Coq developers}
       @para{@it{Legicash} is looking for Academic Collaborators}})


;; Better orient the public at the beginning.
;; TAKE HOME POINTS
;;
;; CONCLUSION before Part IV
;; This is already happening, but without a theory.
;; Everything already has been done in an Ad Hoc way.
;; Systematic way to do it.
;; Generic IDE, Generic debugger, etc.
