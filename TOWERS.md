# Towers review for the thesis editor

These working notes accompany [10-semantics.tex](10-semantics.tex) and
[diagram-db.lisp](diagram-db.lisp). The mathematical references use the
[checked Towers snapshot](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/README.md). Section numbers and diagram
names refer to the drafts used during the Agda review. Follow the current
section titles where names have changed.

## Editorial handoff to Claude

Compare the current chapter and diagrams with the proofs below. Keep edits
already made on `standalone-build`. Check each statement against its own
hypotheses before copying a conclusion to the prose or to a diagram.

1. **Progress preservation.** Include both obstructions, a skipped observation
   and a different choice of branch. Give both sufficient conditions.
   `progressCompose` uses exact lower lifting. For
   [`progressPreservingCompose`](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Progress/Properties.agda),
   the upper layer preserves and reflects progress. The lower layer must
   preserve progress **between upper-observable endpoints**. Its chosen
   middle transition must lift between those representatives. The thesis's
   full subcategory provides this lift. In a general span the proof asks
   for `SplitFull` on the upper concrete leg.
2. **Termination.** Check the direction of the implication on the recovery
   suffix. From an observable endpoint recover a witness at the terminal
   source. Dead-end freedom alone can hold vacuously there. State the
   `TerminalObservable` premise, or derive it by observability and
   reflection along stuttering transitions. Check the converse separately,
   especially `ProgressOrEnabled`. Keep the two terminal counterexamples.
3. **Liveness.** Draw both the initial and residual lag. Require fresh work
   to meet the threshold. Show why exact matching can fail on the parity
   example. Distinguish ordinary and strong liveness, and segment length
   from the measure of a composite effect. Compare the old strong step
   preservation claim with the actual hypotheses in the bounds proofs.
4. **Completeness and recovery.** Keep the prefix overshoot unrestricted.
   Draw the upper recovery followed by exact lower lifting of its suffix.
   Only that suffix needs to meet the middle simplicity test. Keep the
   two concrete budgets distinct. The independent safe-point proposal
   below is future work.
5. **Terminology and scope.** Use the [Agda terminology](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/NAMING.md)
   for the glossary. Check which leg is full, where existence is truncated,
   and which witnesses comparisons preserve. Keep arbitrary states and
   equations between effects throughout. The former Towers TODO was an
   early plan. Its proposed monotonicity lemma for simplicity tests was
   outside the chapter and remains optional.

After editing, rebuild the thesis and inspect the rendered diagrams against
the proof inputs and outputs. The [original plan](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/TODO.md) and
[original talk outline](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/towers.md) remain available for provenance.

## Guide to the supporting material

* [Why categories?](#why-categories) and the chapter notes follow the Agda review.
* [Diagram audit](#diagram-audit) records the earlier figure identifiers.
* [Recovery proof](#when-observability-composes) gives the two-layer calculation and budgets.
* [Climbing notes](#which-properties-survive-composition) include the trace diagrams.
* [Terminology comparisons](#established-names-considered) suggest related work to verify.
* [Talk outline](#why-towers-of-implementation) preserves the author's presentation notes.

## Why categories?

We want to unify the zoo of computational formalisms without adding
another species. Each formalism can keep its own account of states,
transitions and effects. We use the categorical structure it already
provides to relate systems, even when the two sides of an implementation
use different formalisms.

### One theory for many notions of effect

A reachability preorder records only whether one state can reach another.
The free category on a labelled transition graph remembers every step.
Between these extremes, we can identify histories that differ only in the
order of independent updates, while retaining the order of writes to a
shared log. Even two computations that return to their starting state
can have different effects.

In each case, states are objects, effects are morphisms, and sequential
execution is composition. We can ask the same question across formalisms.
Given a starting representation and a requested abstract effect, can we
realize that effect concretely? We define
[completeness](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Completeness/Base.agda) once and prove
[its composition law](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Completeness/Properties.agda) once.

Much of the plumbing comes for free. Once we present implementations as
spans of functors, the [general theory of spans](#ordinary-categories-and-wild-bicategories)
supplies identities, composition by pullback, and the laws for regrouping
layers. We can use those laws in every tower. What remains to prove for
each implementation property is whether it survives composition and under
what hypotheses.

None of this requires a canonical representation of a computation.
Which histories count as the same effect? When we identify two
representations, does it matter *how* we identify them? The systems we
study can give different answers to both questions.

### Independent composition without a canonical history

In a categorical product, each component keeps its own effects and their
order. An idle component contributes its identity. The identity laws give

$$(f,1) \star (1,g) = (f,g) = (1,g) \star (f,1).$$

No global schedule is needed to describe the combined effect.
[Completeness and recovery](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Parallel/Properties.agda) follow
componentwise for indexed families with pointwise tests. If the order of
writes to a shared log matters, we must model that interaction explicitly.

Even starting with free histories, we encounter quotients as soon as we
compose independent systems. Take two free categories on one loop each.
Their path pullback over the terminal category gives their product.
The [resulting grid](https://github.com/fare-patches/cubical/blob/cd2edd6d92eab909f2dec4d5804044cc41b405cd/Cubical/Categories/Span/Split/Examples.agda)
has effects in $\mathbb{N} \times \mathbb{N}$. We can read an effect
as a word of east and north steps modulo commutation. We can even pick
a canonical word by putting all east steps first. But that choice cannot
respect composition. The same diagonal would have to be represented by
both east-then-north and north-then-east. Working directly with the
quotient lets us compose effects without ever choosing a word.

### When the identification itself matters

A similar question arises when we stack implementations. The upper layer
supplies a concrete state and the lower layer supplies an abstract state
of the same intermediate system. The [path pullback](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Implementation.agda)
keeps both states and a path identifying them. We can transport data
along that path without first converting both states to a common normal
form. In homotopy type theory, two paths with the same endpoints can
act differently on the data we transport.

For example, [ObservationWitnesses](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/ObservationWitnesses.agda)
gives each state two observation witnesses. By univalence, swapping them
defines a path from the implementation to itself. Transporting the witness
`false` along that loop returns `true`. Transporting it along the constant
loop returns `false`. Knowing the endpoints alone loses that distinction.

Cubical Agda also lets us say when we are done with those distinctions.
In the [wild bicategory](#ordinary-categories-and-wild-bicategories) we
can examine the particular comparison relating two implementations.
To obtain the ordinary category, we take a set quotient by invertible
comparisons. We can then compose equivalence classes without choosing
representatives, and all proofs of equality between two such classes
agree.

## §§3.1 and 3.3.1 — Partiality, soundness and category laws

[Implementation](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Implementation.agda) takes the apex and both
functors as data. A transition in the apex has an abstract interpretation
and a concrete effect. Neither effect needs a canonical decomposition.

### Soundness and fullness of the concrete leg

[Soundness](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Soundness/Base.agda) defines soundness for a span
$A \xleftarrow{\phi} O \xrightarrow{j} C$.
A span is `isSound` when its concrete leg $j$ presents a full subcategory of
$C$. This has two independent requirements.

* On states, $j$ is an embedding. For each concrete state $c$, the type
  of pairs $(x,p)$ with $p:j(x)=c$ is a proposition. This allows
  unobservable states and higher paths between states.
* On transitions, $j$ is fully faithful (`isFullyFaithful`). For every
  $x,y$ in $O$, the map from $O(x,y)$ to $C(j(x),j(y))$ is an
  equivalence. Every concrete transition between the given endpoints
  has a unique lift.

`View.ObservationWitness I c` denotes the fiber
of the concrete leg over $c$. `observationUnique` proves that soundness
makes this fiber a proposition. It may be empty. An implementation can
leave a state unobservable, but it must account for every concrete
transition between observable states, even one passing through
unobservable states.

`soundId` and `soundCompose` prove closure for arbitrary spans. In the
pullback, the second projection inherits both properties from the upper
concrete leg. Composing it with the lower concrete leg gives the result.
[Towers.Examples.Categories](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Examples/Categories.agda) packages these laws as `SoundBicategory` and
its ordinary quotient `SoundCategory`.

For fixed $x,y$ in $O$, `isFull` says that every concrete effect from
$j(x)$ to $j(y)$ has a preimage in $O(x,y)$. Applying $\phi$ to any lift
gives an abstract effect. Fullness alone says nothing about what external
observers can distinguish.

* `isFull` uses Cubical's propositionally truncated existence.
  `SplitFull` supplies a preimage. Both hold for the identity, compose,
  and follow from full faithfulness of $j$.
* `isLocallyInjective` requires equal abstract images whenever the
  concrete images agree, for fixed endpoints. It holds for identities,
  composes, and follows from faithfulness of $j$.

### Interpretation reads the span in reverse

An implementation goes from $A$ to $C$. The thesis reads it backwards
to interpret concrete computations in abstract terms. For a sound span,
this gives the partial functor $\phi \circ j^{-1} : C \rightharpoonup A$.
Here $j^{-1}$ is defined on the full subcategory of observable states.
Each such state has a unique observation witness, and each transition
between them has a unique lift.

Interpreting transitions between **fixed witnesses** requires less.
In [Towers.Interpretation](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Interpretation.agda), `Meaning.fullImage`
is the full image of $j$. It keeps the objects of $O$ and takes all
morphisms from $j(x)$ to $j(y)$ in $C$. The functor `project` is the
identity on objects, and `include` is the identity on each hom-set.
`Meaning.factorization` proves `include ∘F project ≡ j`, and
`Meaning.includeFullyFaithful` proves that `include` is fully faithful.
Both results hold for every span.

If $j$ is full and parallel lifts agree under $\phi$, then
`Meaning.Descent.meaning` interprets the full image in $A$ without choosing
lifts. Its `factor` law states `meaning ∘F project ≡ φ`.
`Meaning.necessary` proves that any such interpretation requires agreement,
and `Meaning.Descent.unique` proves uniqueness on each hom-set.
These hypotheses alone do not give a unique witness for each observable state.

### Anafunctors in either direction

[Makkai (1996)](https://doi.org/10.1016/0022-4049(95)00029-1) introduced
anafunctors for ordinary categories. In the span formulation recalled by
[Roberts (2012, p. 789)](https://emis.de/ft/9145#page=2), the leg over
the source is surjective on objects and fully faithful.

Reading backwards, fully faithful $j$ gives a partial anafunctor from
$C$ to $A$, defined on the observable part of $C$. Between two witnesses
over the same concrete state, the unique lift of its identity is an
isomorphism, so their abstract meanings are isomorphic. If $j$ is
surjective on objects, this interpretation covers all of $C$ without
choosing witnesses. Soundness adds uniqueness up to a path in the fiber.
When $O$ and $C$ are univalent,
full faithfulness already implies this embedding on objects
([`isFullyFaithful→isEmbd-ob`](https://github.com/fare-patches/cubical/blob/cd2edd6d92eab909f2dec4d5804044cc41b405cd/Cubical/Categories/Functor/Properties.agda)).

Reading forwards, totality, local totality and faithfulness of $\phi$
give an anafunctor from $A$ to $C$. Given representatives and lifts,
[`inducedFunctor`](https://github.com/fare-patches/cubical/blob/cd2edd6d92eab909f2dec4d5804044cc41b405cd/Cubical/Categories/Span/Relation/Functor.agda)
constructs an ordinary compiler $A \to C$ directly from the span.
Here the identity of an abstract state lifts to an isomorphism between
its representatives, relating different concrete encodings under $j$.

Partial functors and the graph spans of ordinary functors are both
special cases. An arbitrary span relates concrete and abstract computations.
Observability, completeness and composition still make sense for that relation.

### How soundness can fail

**Omission of effects** violates fullness. In
[Omission](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/Omission.agda), `silentOnly` observes
the only concrete state. Its concrete leg is faithful but admits only
the identity. The concrete machine can also perform an idempotent event.
That event has no lift (`missing`), and no continuation can undo it
(`noRecovery`).

**Confusion of effects** violates faithfulness. In
[Confusion](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/Confusion.agda), the same full
concrete leg maps two distinct apex transitions to the concrete identity.
Changing only the abstract leg reveals two different consequences.

* In `ambiguous`, $\phi$ distinguishes the event from the identity.
  The two lifts give conflicting abstract meanings (`ambiguousMeaning`).
* In `agreed`, $\phi$ identifies the two lifts. They are redundant.
  A functorial interpretation exists (`interpretation`), yet the span
  still fails structural soundness (`agreedNotSound`).

**Confusion of states** violates the embedding requirement. In
[ObservationWitnesses](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/ObservationWitnesses.agda),
each concrete state has two witnesses distinguished by a Boolean.
They agree on the abstract state (`agrees`), and the concrete leg is
fully faithful. Even so, the two witnesses are distinct (`notSound`).

### Ordinary categories and wild bicategories

[Implementation](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Implementation.agda) takes plain categories as systems and uses
the library's path pullback for `_I⋆_`. The left and right unit laws and
associativity are isomorphisms of spans. No simplicity tests are required.

* In `Spans` a 1-cell is a span. A 2-cell maps the
  apexes and supplies a commuting path for each leg.
* In `SpanCategory` a morphism is a class of spans up to
  invertible comparison. The unit and associativity isomorphisms give
  equations in this category. [Category](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Category.agda) also
  constructs decorated versions. In `Forgetful`, `arrowId` and `arrowSeq`
  follow by reflexivity because the decorated operations use the same
  identity and composition.

Why keep the wild version? [ObservationWitnesses](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/ObservationWitnesses.agda)
gives two obstructions. Two Boolean witnesses per state can be exchanged
without changing any underlying transition. By univalence this yields
a nonconstant loop of implementations. One universe higher a comparison
can choose a type as the output observation witness while preserving
every state and arrow. The same Boolean swap then gives a nonconstant
loop of comparisons. An ordinary bicategory requires the comparisons
between fixed 1-cells to form a set. Keeping these comparisons intact
therefore calls for wild hom-categories. We require natural isomorphisms
and the triangle and pentagon paths, with no further higher coherence.

### Adding properties

Cubical's `Decoration` supplies identity and composition operations for
a family of choices. The product
`splitTotalDecoration ×ᴰ splitLocallyTotalDecoration` combines them
componentwise. Applying `decorated` admits all span maps. To preserve
choices of states, start with marked spans. To preserve chosen lifts as
well, use `HomProperty₂` to restrict comparisons by a proposition.

[Towers.Examples.Categories](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Examples/Categories.agda) specializes Cubical's
[`SpansWithChoices`](https://github.com/fare-patches/cubical/blob/cd2edd6d92eab909f2dec4d5804044cc41b405cd/Cubical/Categories/Span/Choices.agda)
as `PreservingTotalLocallyTotalBicategory`. Its homotopy category is
`PreservingTotalLocallyTotalCategory`.

Given an implementation $I$ and witnesses `s : SplitTotal I` and
`l : SplitLocallyTotal I`, use `withChoices I (s , l)` from
`Cubical.Categories.Span.Choices`. It marks an apex object by an abstract
state and a path from its chosen representative to that object.
Composition pairs marks. A comparison acts on marks and preserves
selected transitions. The equivalence `cellChoicesEquiv` identifies
this data with a span map, a path in each fiber carrying the chosen
representative to the target choice, and preservation of selected
transitions. The path includes the proof of meaning.
`cellRepresentatives` extracts it from a comparison.

For a span with choices, `inducedFunctorWithChoices` passes the stored
representatives and lifts to `inducedFunctor`. When $\phi$ is faithful,
each abstract transition has a unique lift between the chosen representatives.
Uniqueness forces these lifts to respect identities and composition.

`Forgetful.bicategory P` and `Forgetful.category P` retain the evidence
on 1-cells and allow every comparison. The identity span map then gives an
invertible comparison between any two choices on the same implementation.
`Forgetful.forgetWitnesses` proves that they give the same morphism in the
quotient, in particular in `TotalLocallyTotalCategory`.

Properties with interface or budget hypotheses qualify once those hypotheses
are guaranteed for every composable pair of the systems under consideration.

### Preserving chosen lifts

[Towers.Examples.Categories](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Examples/Categories.agda) gives the stricter `PreservingLocallyTotalBicategory`
and `PreservingLocallyTotalCategory`. Fix the two observable endpoints. A concrete effect
is selected if lifting its interpretation gives back that very effect.
A comparison must send every selected effect to a selected effect.
Consequently an invertible comparison relates the choices in both
directions. This is stronger than knowing that some lift exists.

In the path pullback an effect is selected precisely when both component
effects are selected. The associator rebrackets those effects, retaining
both matches.

The condition concerns chosen effects at fixed endpoints. It imposes
no condition on the choice of an initial representation by totality.

## §3.2.2 — Completeness

[Completeness](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Completeness/Properties.agda) and [Structural](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Structural.agda)
give the identity and composition proofs alongside the properties.

| Property | Identity | Composition | Sufficient conditions |
| --- | --- | --- | --- |
| Completeness for all transitions | `completeAllId` | `completeAllCompose` | None |
| Completeness for simple transitions | `completeId` | `completeCompose` | Middle tests compatible, automatic for a shared `SimpleSystem` |
| Step completeness | `stepCompleteId` | `stepCompleteCompose` | The lower layer lifts all middle transitions |
| Totality | `Structural.splitTotalId` | `Structural.splitTotalCompose` | None |
| Local totality | `Structural.splitLocallyTotalId` | `Structural.splitLocallyTotalCompose` | None |

Totality means that the interpretation covers every abstract state.
Local totality means that it is full at each fixed pair of representatives.
The table uses chosen witnesses, `SplitTotal` and `SplitLocallyTotal`.
[Structural](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Structural.agda) also provides the mere forms
`isTotal` and `isLocallyTotal` for arbitrary spans.

### Convertibility

`Convertibility` lifts the identity along a specified equality of meanings.
[The lifting theorem](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Lifting.agda) `Lifting.decomposition` proves the two implications between totality
with local totality and totality with completeness for all transitions
and convertibility. `Lifting.mereDecomposition` proves the same
statement with existence truncated separately at each request.
First realize the requested transition, then convert
its endpoint to the required representative. Neither operation guarantees
simplicity. This is why the old term “strong completeness” was misleading.

### Prefix completeness (formerly weak completeness)

Progress preservation lets the implementation choose how to make progress.
[Prefix completeness](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Completeness/Base.agda) lets the caller
specify a direction. Given a request
$h$, the implementation must realize $h \star k$ for some continuation $k$
of its choosing. For example, a request to print “hello” permits printing
“hello!” if the effects compose by concatenation. Printing “goodbye” alone
would make progress but would fail that request. Exact completeness requires
the effect “hello” itself.

Factorization alone cannot guarantee a stopping point immediately after $h$.
The identity implementation chooses the identity continuation.
For the ordinary pullback, [`prefixCompleteCompose`](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Completeness/Properties.agda)
proves composition when both layers are prefix complete, the upper
layer is observable, and the lower layer can lift the upper layer's
simple recovery suffixes exactly.

1. The upper layer realizes $h \star k$ with middle effect $m$.
2. The lower layer realizes $m \star d$, overshooting by $d$.
3. Starting at the upper observation reached by $m$, apply upper
   observability to $d$. This yields a simple suffix $s$ and an
   upper transition with middle effect $d \star s$ and abstract effect $u$.
4. Lower completeness lifts $s$ exactly from the lower endpoint.

Both layers now agree on $m \star d \star s$. The resulting abstract
effect is $h \star (k \star u)$, so the requested prefix survives.
Neither overshoot needs to be simple. This proof never combines two
simple suffixes.

[The three properties together](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Observation/Composition.agda)
are closed under identity and composition on `SimpleSystem`s. Closure
of simplicity under composition enters there through the separate
proof of observability.

#### Why totality alone does not suffice

Take the middle chain 0 → 1 → 2. The upper layer observes the full
subcategory on 0 and 1. The lower layer has the same three states as
the middle, with just 0 → 2 and 1 → 2 besides identities. It interprets
0 → 2 as the composite through 1. Both layers are total and prefix
complete. In particular, the lower layer can answer a request for
0 → 1 by overshooting to 2. But from 0 the composite can only stay at
0, since 2 is invisible above. The representative of 1 exists and is
unreachable from 0. [`upperNotObservable`](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/Overshoot.agda)
pinpoints the failure of step 3. From 2 there is no return to an upper
observation, even if every transition counts as simple.

## §3.2.3 — Progress and liveness

[Liveness](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Base.agda) allows an observation to leave a
residual effect. The next interval begins with that residual.
[Strong liveness](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Properties.agda) requires the observed
concrete effect itself to be acceptable. `strong→live` proves that strong
liveness implies liveness. The fresh transition makes progress, so
prepending the residual preserves progress by `transˡ`.

The [infinite-trace diagram](#infinite-runs) still applies.
Each step carries its own morphism. For ordinary liveness, the initial
lag followed by a finite trace prefix must equal the observed effect
followed by the new lag. Strong liveness requires the observed effect
to equal the prefix itself. [`traceLiveness` and
`strongTraceLiveness`](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Trace.agda) prove that quantifying
over all such traces gives the same obligations as quantifying over all
rooted productive families. The proofs use neither free histories nor
sethood of states.

The [choice of categories](#why-categories) determines how a step
can factor. In the grid, east and north are both prefixes of
the same diagonal. Either factorization may witness progress. If the
physical order matters, the system must record it in the effect.

[Staggered observations](#staggered-observations) let us
compose liveness using a progress criterion inherited from above.
Strong liveness composes with exact matches. Requiring exact matches
for ordinary liveness can lose progress on
[finite intervals](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/Skipped.agda) and
[infinite runs](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/Parity.agda).

[Bounds](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Bounds/Base.agda) tests fresh work separately
from the initial lag. Use `BoundedLiveness` for the one-transition
condition. `UniformLiveness` supplies a concrete
threshold for every abstract threshold. `boundedLive→live` needs evidence
that executions reach the threshold. Positive real increments alone can
have a finite sum. `countDiverges` extracts a segment of any finite
length. `BoundedStrongLiveness` at index $n$ requires a hit at a boundary
of every segment of $n+1$ progressing transitions.
`MeasuredStrongLiveness` applies to segments of any length whose
[measure](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Progress/Measure.agda) reaches $t+1$ units. The measure
depends only on the composite transition. Since progressing transitions
compose, the same nonempty segment can also be supplied as one step.
In that case only the two endpoints are available for the hit.
[The bound proofs](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Bounds/Properties.agda) include
`boundedStrongLive→strongLive` and composition of uniform thresholds.

### Atomic steps and progress

A transition can contain an atomic step without being atomic itself.
[`ContainsAtLeast C atomic n`](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Progress/Atomic.agda) supplies a
factorization with $n$ designated occurrences. Other effects may precede,
separate or follow them. Prepending or appending any effect preserves
the witness. The zero threshold includes every identity. Every positive
threshold gives a progress criterion provided no factorization of an
identity contains a designated step. In Agda, `atomicProgress` takes the
predecessor of the threshold, so passing zero gives the one-step criterion.

This count depends on the factorization. In the
[idempotent event example](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/Terminal.agda), repeating
the event gives the same effect. That effect admits a factorization with
arbitrarily many occurrences. Recovering a physical event count would
require a semantics that remembers it.

[`segment→contains`](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Bounds/Properties.agda) converts a
segment of $n$ progressing transitions into a containment witness
by taking one designated occurrence from each transition. The
transitions themselves can contain other effects. `atomicDiverges`
therefore shows that productivity for the one-occurrence criterion
suffices to reach every positive containment threshold.

## §3.2.4 — Termination soundness and dead-end freedom

[Progress](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Progress/Properties.agda) proves that termination soundness composes with
matching progress structures and `SplitFull` on the lower concrete leg.
The identity has the same progress test on both sides (`terminationSoundId`).
For composition, the lower terminal witness gives the endpoint. Lifting the prefix between
the fixed endpoints gives a middle transition to which the upper theorem
applies. Soundness of the lower layer supplies these lifts.
`TerminationSoundness` requires every reachable terminal
concrete state to be observable with terminal meaning. Terminal means
there is no outgoing progress transition. Identities are always available.

`DeadEndFreedom` (formerly relevance) requires that when the starting
meaning permits progress, every concrete prefix extends to observable
progress on both sides. Taking the empty prefix gives progress preservation.
For the identity, `deadEndFreeId` assumes that progress is decidable
and that stuttering preserves enabledness. For the converse, recovery must yield progress on both sides or leave
abstract progress enabled (`ProgressOrEnabled`).

Progress preservation can fail to compose for two independent reasons.
In [Skipped](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/Skipped.agda) the lower layer skips
the upper observation. In [BranchChoice](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/BranchChoice.agda)
all three systems have the same states and every state is observable.
Both $a → b$ and $a → c$ make middle progress. Only $a → b$ makes
abstract progress. The lower layer can answer either request with
$a → c$, its only move from $a$. Thus even perfect agreement on states
leaves the composite unable to make abstract progress.

[`ProgressComposition.progressPreservingCompose`](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Progress/Properties.agda)
proves a sufficient condition for ordinary pullback composition.
The upper layer preserves progress and reflects it along observed
transitions (`ReflectsProgress`). The lower layer preserves progress
with the middle test restricted to progressing transitions between
upper-observable states (`ObservedProgress`). The upper layer's move
witnesses that such a transition is enabled. The lower layer may choose
a different one. Upper `SplitFull` lifts that actual choice between the
specified representatives, and reflection gives abstract progress.
For a sound upper layer, full faithfulness supplies this lift via
`fullyFaithful→splitFull`.

[Terminal](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/Terminal.agda) separates the two properties.

* A terminal abstract state makes dead-end freedom vacuous. A concrete
  transition to an invisible terminal state still violates termination soundness.
* A repeatable concrete event interpreted as identity makes termination soundness
  vacuous. The abstraction has a possible move, but the implementation
  never makes it. This violates both dead-end freedom and liveness.

`progressPreserving→terminationSound` needs terminal observability. Recovery and
reflection of observation along stuttering transitions suffice for that
premise (`observableProgressPreserving→terminationSound`). Conversely,
`terminationSound→deadEndFree` assumes recovery, `ProgressOrEnabled`,
unique observation witnesses, decidable concrete enabledness and reflection
of concrete progress at observable endpoints. These hypotheses suffice
without assuming that state spaces are sets.

## §3.2.5 — Observability

When identities are simple, `observableId` appends the identity at the
endpoint. The same proof gives `boundedObservableId` if the budget
also admits identities. `observableCompose` allows separate tests for lower recovery, lower
lifting and composite recovery. For subadditive costs,
`boundedObservableCompose` adds the two concrete budgets.

[Towers.Examples.Categories](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Examples/Categories.agda) uses the
[composition laws](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Observation/Composition.agda)
to construct `ObservableAndCompleteCategory` for
systems with a shared middle test and simple transitions closed under
identity and composition. Before quotienting, `ObservabilityAndCompleteness`
supplies witnesses for both recovery and exact lifting. Comparisons may forget these choices.

In an arbitrary span the recovered concrete execution must be the image
of an apex transition from the given representative. `forgetEffect` forgets
that transition to obtain endpoint recovery. `liftRecovery` reconstructs it
given `SplitFull`. [Omission](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/Omission.agda) shows why the
distinction matters even with a single state.

[Observation](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Observation/Base.agda) defines restricted, budgeted and
strong variants. Strong observation gives a meaning on reachable states
independent of the recovery up to the supplied relation. Agreement with
the original interpretation uses simple identities. The identity case (`stronglyObservableId`) needs
simple futures to agree modulo that relation. [Composition](#when-observability-composes)
covers ordinary recovery and its counterexample.

## §§2.3 and 3.3 — Parallel systems

[Parallel](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Parallel/Properties.agda) constructs independent products and proves
componentwise completeness and recovery. An external barrier resembles a runtime
asking selected threads to stop for garbage collection. For each selected
component, `Barrier.synchronize` returns the observation transition and
a proof that it accounts for the interrupted computation followed by
the simple recovery suffix. Unselected components perform the identity
during recovery, regardless of what they did before the barrier.
The proof assumes identities are simple. It does not assume the product can
execute on an arbitrary shared machine.

## Remaining work

Audit the stronger liveness and observation variants individually for
composition and hypotheses. Formalize the general control constructions,
communication constraints and the remaining examples from Chapter 2.
This development does not cover later thesis chapters.

### Future work — Independently chosen safe points

A compiler built as a whole can arrange for adjacent layers to reach
safe points together. Independently developed layers may each offer
frequent safe points without ever agreeing on one again. The current
`Implementation` uses one span for both observation and realization.
Its ordinary composition by path pullback aligns the two middle states.
We will retain that model while investigating how to compose layers
whose safe points need not coincide.

Let $U$ implement $A$ in $M$ and $L$ implement $M$ in $C$. Write $x$
and $y$ for witnesses in the upper and lower layers respectively. The
direction of the simple middle transition depends on which way we travel.

| Operation | Middle transition | What it accomplishes |
| --- | --- | --- |
| Climb by observation | $φ_L(y) → j_U(x)$ | Advance from the state reported below to one observable above. |
| Descend by realization | $j_U(x) → φ_L(y)$ | Advance from the state requested above to one realizable below. |

These directions suggest two comma constructions with admissible lags.
[Staggered liveness](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Staggered.agda) already uses the
second direction. A future *skew implementation* might carry separate
observation and realization spans, with laws relating their round trips.
An open question is whether those laws amount to an adjunction. We
should determine when using the same span twice with exact matches
recovers the aligned theory and its composition laws.

The round-trip laws must account for effects. Suppose climbing commits
us to a simple middle transition $s$ and descending advances by a
further simple transition $r$. The middle computation must account for
$s \star r$, even when the composite exceeds either simplicity budget.
Resuming in place requires a continuation from the interrupted concrete
state. Migration may instead construct a fresh representation on another
system. Both must respect the effects committed to during observation.

Often the point of choosing a simplicity criterion is to keep the skew
small enough that, after a round trip, the caller can pick up where it
left off without tracking the skew. Sometimes the round trip restores
the original state with identity effect. In other cases it suffices that
the caller can resume the same computation with the same observable
effects. For example, a runtime may finish internal bookkeeping while
the program remains at the same instruction. This guarantee depends on
what the caller can observe and do next. A bound of one instruction
alone still permits an irreversible output or a choice of branch.

## Diagram audit

The historical identifiers below refer to the supplied `diagram-db.lisp`. Black data
are inputs and blue data are witnesses. Check each diagram against
the definition in its subject module, including which endpoint is fixed.

| Diagram | Agda reading and editorial action |
| --- | --- |
| `soundness`, `completeness` | The original full inclusion satisfies `isSound` exactly for proposition-valued observation. The reverse direction uses `CompletenessForAllTransitions`. Neither carries a simplicity budget. |
| `totality`, `fullness` | `SplitTotal`, `SplitLocallyTotal`. Rename the second in the thesis. Both concrete endpoints are inputs for local totality. |
| `step-completeness` | [`StepCompleteness`](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Completeness/Base.agda) limits the request to A₁ and allows arbitrary C. The lower layer may need to lift a non-atomic effect. |
| `weak-completeness` | Rename to `PrefixCompleteness`. Composition uses upper observability and lower completeness for compatible middle tests. Totality alone fails (§3.2.2). |
| `non-advancing-preserves-observability` | Omitted. No proof needs forward preservation of observation. Termination soundness uses `ReflectsObservation` along a stuttering recovery suffix. |
| `liveness`, `bounded-liveness` | Interior cuts are permitted. A single progress transition is the special bound discussed above. |
| `strong-liveness`, `bounded-strong-liveness` | Use the supplied boundaries between progressing transitions. [`MeasuredStrongLiveness`](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Bounds/Base.agda) requires the measure of the composite effect to reach a positive threshold (index t means t + 1 units). [`measured→counted`](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Bounds/Properties.agda) requires every segment of the specified length to meet that test. |
| `relevance`, `advance-preservation` | The abstract progress transition in the premise witnesses enabledness. The output transition can differ. Dead-end freedom tests the whole extended concrete transition. |
| `observability`, `observability-3` | Only the suffix is constrained. An observable endpoint suffices given `SplitFull`. Otherwise require an apex transition for the whole composite. The two suffixes must compose into an accepted suffix. Their tests may differ. |

The thesis calls the concrete inclusion injective. Agda permits distinct
witnesses of observability for one state. Require proposition-valued fibers
when literal injectivity of the inclusion on objects is intended.

# When observability composes

An observable implementation can always bring an interrupted computation to one of its own safe points. At that point the machine may still be halfway through an operation of the language above it. To finish the upper operation, the lower implementation must realize the particular continuation chosen by the upper implementation, starting at the concrete state where it just stopped.

This develops the argument in §§3.2.2 and 3.2.5. The formal statements are
[`observableCompose`](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Observation/Properties.agda) and
[`completeCompose`](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Completeness/Properties.agda).

## Model

Write the lower implementation as $A \xleftarrow{F} O \xrightarrow{j} C$.
The apex $O$ and the two functors are independent data. A witness that
$c$ is observable consists of $x$ in $O$ and a path from $j(x)$ to $c$.
Soundness makes these witnesses unique and $j$ fully faithful.
Neither composition theorem below requires soundness.
The upper implementation $P \xleftarrow{G} U \xrightarrow{i} A$ composes
with it by pullback $U \times_A O$. A lower transition appears in the
pullback with an upper transition matching its interpretation.

At the middle level, $S_M^U$ tests transitions produced by the upper
implementation and $S_M^L$ tests requests accepted by the lower one.
Both composition proofs use `MiddleCompatible`, which gives
$S_M^U(u) \to S_M^L(u)$ for every middle transition $u$.

Observability also uses three tests on concrete transitions.
`ComposableTests R L T` says that whenever $s$ passes the lower recovery
test $R$ and $t$ passes the lower lifting test $L$, their composite
$t\circ s$ passes the resulting recovery test $T$. Choosing the same
test for all three gives the special case `ClosureUnderComposition`. Neither proof
requires identity closure or proof irrelevance.

* **Observability (safe-point recovery).** Start at $o$ in $O$ and take a
  concrete prefix $f:j(o)\to x$. Find a transition $h:o\to y$ in $O$ and a
  simple suffix $s:x\to j(y)$ satisfying $j(h)=s\circ f$. The equation
  makes the whole recovered execution interpretable. An observable endpoint
  alone suffices when $j$ supplies lifts between fixed endpoints.
* **Completeness on simple transitions.** For each $o$ in $O$ and each
  $u:F(o)\to a$ satisfying $S_M^L$, find $k:o\to y$ in $O$ with $j(k)$
  simple and $F(k)=u$. The endpoint and the lift may depend on $o$.

## Composition theorem

If both layers are observable and complete under the compatibility
conditions above, the composite is observable with test $T$ and
complete with concrete test $L$. Start at $(b,o)$ in the pullback. We suppress transport along
the matching path $i(b)=F(o)$ in the following argument.

**Recovery.** Interrupt after a concrete prefix $f:j(o)\to x$.

1. Lower recovery yields $s:x\to j(y)$ passing $R$ and $h:o\to y$ with
   $j(h)=s\circ f$. The interpretation $F(h)$ is a middle prefix.
2. Upper recovery yields a simple $u:F(y)\to i(d)$ and $v:b\to d$ with
   $i(v)=u\circ F(h)$. The middle compatibility hypothesis makes $u$
   eligible for lower lifting.
3. Lower lifting at **$y$** yields $k:y\to w$ with $F(k)=u$ and $j(k)$
   passing $L$. Thus $j(k)\circ s$ passes $T$. The transition $(v,k\circ h)$
   belongs to the pullback because $i(v)=F(k\circ h)$. Its concrete
   effect is $j(k)\circ s\circ f$.

**Lifting.** Given a simple top transition starting at $G(b)$, lift it
through $G$ from $b$. The result $v$ has simple middle effect $i(v)$.
Lift that effect through $F$ from $o$ to get $k$. The pair $(v,k)$ has
the requested interpretation and simple concrete effect $j(k)$.

Only lower lifting is used for composite recovery. Upper lifting enters when proving composite lifting, which lets the argument iterate up a finite tower.

A pullback state includes a path between middle states. `liftAlong` and
`extendAlong` use path induction to start a lift or extension across that
path. The two resulting transitions must match along the paths at both
endpoints. [`stitch`](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Paths.agda) combines a change of source and a change of target
into the required dependent path. This retains the choice of representatives
even when states have higher paths.

## If “simple” means bounded

[Observation](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Observation/Properties.agda) proves `boundedObservableCompose`
for any subadditive concrete cost. If lower recovery costs at most $r$
and lifting an accepted middle suffix costs at most $l$, composite
recovery costs at most $r+l$. For instance, two budgets of 100 give a
budget of 200. The interrupted prefix contributes nothing to this sum.

For example, take additive path length and monotone bounds. Let lower and upper recovery cost at most $r_L$ and $r_U$ steps in their respective concrete machines. Suppose lifting a simple middle transition of length at most $n$ costs at most $L(n)$ bottom steps, and lifting a simple top transition of length at most $n$ costs at most $U(n)$ middle steps. Provided the domains include the bounds used, composite recovery costs at most $r_L+L(r_U)$ and composite lifting costs at most $L(U(n))$.

## A finite counterexample

Take the following directed graphs, their free path categories, and all paths as simple.

| Level | Generating edges | Interpretation |
|---|---|---|
| Top | A single state $p$ | |
| Middle | $a_0\to a_1\to a_2$ | The full subcategory on $a_0,a_2$ maps to $p$ and its identity |
| Bottom | $c_0\to c_1$ | Every state and path is observable. The edge maps to $a_0\to a_1$ |

Lower recovery always chooses the identity suffix. In the middle, the only interruption needing a nonidentity suffix is at $a_1$, where $a_1\to a_2$ suffices. In the composite only $c_0$ is observable. After $c_0\to c_1$ the only available suffix is the identity at $c_1$, so recovery fails even with an unlimited budget. The exact missing lift is that of $a_1\to a_2$ from $c_1$.

Even surjectivity on middle states would not fix this example. Add an isolated bottom state $c_2$ representing $a_2$. The correct target now has a representative, but no path from $c_1$ reaches it.

[Towers/Counterexamples/MissingLift.agda](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/MissingLift.agda) checks an even smaller variant on two states. The bottom preorder permits $0\to1$ and the middle preorder also permits $1\to0$. Every bottom state is lower-observable; only $0$ is upper-observable. Both layers admit unrestricted recovery. The same upper implementation fails if recovery must stay at the interrupted state (`upperFailsStay`). After $0\to1$, composite recovery requires a bottom return to $0$. The Agda proof `compositeFails` eliminates both possible endpoints of the alleged recovery.

## Terminology

[Observability](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/NAMING.md) requires recovery by a simple transition.
Completeness lifts a requested simple transition from a fixed source.
The earlier term “safe” refers to the simplicity test in these arguments.

## Review of the existing model

* The library's [Span.Properties](https://github.com/fare-patches/cubical/blob/cd2edd6d92eab909f2dec4d5804044cc41b405cd/Cubical/Categories/Span/Properties.agda) proves both unit laws and associativity. The laws require no simplicity tests. [Test.agda](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Test.agda) fixes a test on each `SimpleSystem` when a category needs matching tests.
* `BoundedLiveness` now requires a factorization of the supplied execution. See [the liveness results](#which-properties-survive-composition).
* `ObservationWitness`, both simplicity predicates, and `Progress.isProgress` take values in `Type`. Describing them as subsets would ordinarily require proposition-valued membership. The present types allow richer evidence, and the interpretation can depend on that evidence. The composition proofs preserve it.


## Composition and comparisons

`_I⋆_` is the library's `composeSpan`. A composite transition consists of
an upper transition, a lower transition, and the dependent path matching
their middle effects. The outer functors give its abstract and concrete
effects.

At fixed apex levels the span maps form a wild category. The
[horizontal composition functor](https://github.com/fare-patches/cubical/blob/cd2edd6d92eab909f2dec4d5804044cc41b405cd/Cubical/Categories/Span/Horizontal.agda)
preserves identities and satisfies interchange. The
[coherence proofs](https://github.com/fare-patches/cubical/blob/cd2edd6d92eab909f2dec4d5804044cc41b405cd/Cubical/Categories/Span/Coherence.agda)
establish naturality of the unitors and associator, the triangle, and
the pentagon without requiring the object types to be sets.
The [wild bicategory of spans](https://github.com/fare-patches/cubical/blob/cd2edd6d92eab909f2dec4d5804044cc41b405cd/Cubical/Categories/Span/Bicategory.agda) packages these laws.
[Towers.Category](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Category.agda) defines the general forgetful construction.
[Towers.Examples.Categories](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Examples/Categories.agda) illustrates several
[categories of implementations](#ordinary-categories-and-wild-bicategories).

### Chosen and truncated lifts

[Structural](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Structural.agda) gives implementation names to
[Cubical's relational laws](https://github.com/fare-patches/cubical/blob/cd2edd6d92eab909f2dec4d5804044cc41b405cd/Cubical/Categories/Span/Relation/Properties.agda).
In `TotalityLaws`, `leftTotalCompose` and `rightTotalCompose` give
composition of totality and surjectivity. Their local counterparts
`locallyLeftTotalCompose` and `locallyRightTotalCompose` give composition
of local totality and fullness. The same laws apply to pointwise
truncated fibers (`propTruncFamily`) and chosen preimages (`identityFamily`).

The [grid example](https://github.com/fare-patches/cubical/blob/cd2edd6d92eab909f2dec4d5804044cc41b405cd/Cubical/Categories/Span/Split/Examples.agda)
shows why chosen lifts need not respect composition. East and north
commute on the grid. Recording them as distinct letters in a word
breaks that equation.

For three spans, `leftTotalAssoc` and `locallyLeftTotalAssoc` in
[Span.Relation.Properties](https://github.com/fare-patches/cubical/blob/cd2edd6d92eab909f2dec4d5804044cc41b405cd/Cubical/Categories/Span/Relation/Properties.agda)
both hold by `refl`. Applying the associator to a chosen object or effect
gives the other bracketing's choice, including the equation in its fiber.
In `SplitSpans`, every comparison preserves the selected lifts.
[`SpansWithChoices`](https://github.com/fare-patches/cubical/blob/cd2edd6d92eab909f2dec4d5804044cc41b405cd/Cubical/Categories/Span/Choices.agda)
also requires an action on marks, so comparisons preserve the chosen
representatives as well.

The [equivalence for marked spans](https://github.com/fare-patches/cubical/blob/cd2edd6d92eab909f2dec4d5804044cc41b405cd/Cubical/Categories/Span/Marked/Equivalence.agda)
uses a marked representative over each state and uniqueness in that
marked fiber. For a fixed span map, `actions` identifies an action on
marks with a path in each target fiber preserving the representative
and its meaning. Evaluation on the chosen marks determines the action
everywhere. Conversely, transporting target marks back along those
paths gives the values to extend. The two round trips retain the span
map, even when states have higher paths.

# Which properties survive composition?

[Figure 1](https://github.com/fare/climbing/blob/458ceaa875fc8791237f7c9c992d7821c4b24072/climbing.scrbl#L237-L266)
labels its third panel *Live*. Its [diagram](https://github.com/fare/climbing/blob/458ceaa875fc8791237f7c9c992d7821c4b24072/fig-boundedLiveness.pdf)
specifies **bounded** liveness. The [slides](https://github.com/fare/climbing/blob/458ceaa875fc8791237f7c9c992d7821c4b24072/fci-obt2018.ss#L482-L565)
also name totality, progress preservation and two infinite-run properties.
For those I follow [the thesis](https://fare.tunes.org/tmp/phd/thesis.pdf), §§3.2.2–3.2.4.
All existentials here give witnesses.

| Property | Definition | Identity | Composition and sufficient assumptions |
| --- | --- | --- | --- |
| [Soundness](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Soundness/Properties.agda) | `isSound` | `soundId` | `soundCompose`, no extra assumptions |
| [Totality](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Structural.agda) | `SplitTotal` | `splitTotalId` | `splitTotalCompose`, no extra assumptions |
| [Completeness, all transitions](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Completeness/Properties.agda) | `CompletenessForAllTransitions` | `completeAllId` | `completeAllCompose`, no extra assumptions |
| [Completeness, simple transitions](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Completeness/Properties.agda) | `Completeness` | `completeId` | `completeCompose`, compatible middle tests |
| [Prefix completeness](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Completeness/Properties.agda) | `PrefixCompleteness` | `prefixCompleteId` | `prefixCompleteCompose`, upper observability and lower completeness for compatible middle tests |
| [Observability](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Observation/Properties.agda) | `Observability` | `observableId`, simple identities | `observableCompose`, lower simple lifting, compatible middle tests and `ComposableTests` for suffixes |
| [Progress preservation](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Progress/Properties.agda) | `ProgressPreservationFor` | `progressId` | `progressCompose`, lower layer lifts the requested progress transition |
| [Termination soundness](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Progress/Properties.agda) | `TerminationSoundness` | `terminationSoundId` | `terminationSoundCompose`, matching progress structures and lower `SplitFull` |
| [Bounded liveness](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Bounds/Properties.agda) | `BoundedLiveness` | `boundedLiveId` | `boundedLiveCompose`, staggered observations and a shared middle progress criterion |
| [Uniform liveness](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Bounds/Properties.agda) | `UniformLiveness` | `uniformLiveId` | `uniformLiveCompose`, staggered observations and matching middle thresholds |
| [Liveness](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Properties.agda) | `Liveness` | `liveId` | `liveCompose`, staggered observations and a shared middle progress criterion |
| [Strong liveness](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Properties.agda) | `StrongLiveness` | `stronglyLiveId` | `stronglyLiveCompose`, exact matches and a shared middle progress criterion |

[Implementation](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Implementation.agda) defines the identity and
composition, upper layer first. The identity proofs use the same test
on both sides. The staggered identity lemmas concern the liveness of
`idImpl`. They do not assert unit laws for the comma construction.
See [the recovery argument](#when-observability-composes) for how
completeness supports the composition of observability.

Measured strong liveness also takes a natural-valued progress measure. Identities never count
as progress, and extending a progressing transition on either side
preserves progress. The identity implementation satisfies liveness
for every such criterion.

For bounded liveness, one option is a positive threshold on a measure
that vanishes on identities and never decreases under extension.
For example, use $P(h) = (m \leq \ell_A(h))$ for abstract transitions and
$Q(f) = (n \leq \ell_C(f))$ for concrete transitions. [ProgressMeasure](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Progress/Measure.agda)
uses natural numbers. Its `atLeast` family
indexes each positive threshold by its predecessor.
The proofs do not use additivity. A family of bounds composes pointwise by
choosing a lower output threshold that meets the upper input threshold.

## Staggered observations

Figure 1 starts the concrete interval exactly at an observation. It ends
the interval *after* an observation, with a residual concrete effect.
Where does the next interval start? Its first state is the endpoint of
that residual. Carry the residual forward as the initial lag.

For an observation $x$, let $d : j(x) → c$ be that lag. Given fresh work
$f : c → z$ meeting the input threshold $Q$, find an observed transition
$g : x → y$ and a residual $e : j(y) → z$ satisfying

$$d \star f = j(g) \star e \qquad P(\phi(g)).$$

```mermaid
flowchart LR
  X["j(x)"] -->|initial lag d| C["c"]
  C -->|fresh work f| Z["z"]
  X -->|"observed effect j(g)"| Y["j(y)"]
  Y -->|residual e| Z
  X -.-> AX["φ(x)"]
  Y -.-> AY["φ(y)"]
  AX -->|"abstract progress φ(g)"| AY
```

The dotted links relate the two views of the same observation. The two
solid routes from $j(x)$ to $z$ must give the same concrete effect.

The criterion $Q$ applies to $f$ alone. Repeating the construction starts at
$y$ with lag $e$. For successive intervals the two squares give

$$d_0 \star f_1 \star f_2 = j(g_1) \star j(g_2) \star d_2.$$

The middle residual drops out by substitution and associativity alone.
No extra transition is appended beyond the supplied endpoint. The law
accounts for effects. It makes no claim about distinct physical events
when the semantics identifies them.

Setting $d$ to the identity recovers Figure 1. Conversely,
prepending $d$ preserves $Q$ by the progress law `transˡ`. We can then
apply the diagram to $d \star f$. The difference is how we stack layers.

The [staggered span](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Staggered.agda) uses the comma
category of the upper concrete leg and lower abstract leg. Its middle
witness is a transition $j_U(x) → \phi_L(y)$, which can be noninvertible.
The lower layer supplies a middle effect meeting $Q$. The upper layer
consumes exactly that effect and passes on its residual. A higher layer
can dictate $Q$, for example by needing two ticks before it can promise
one tick of progress. Neither composition proof requires arbitrary cuts.

For infinite runs we apply strong liveness to staggered observations.
The initial lag followed by an acceptable effect must equal the observed
effect followed by the residual. The observation may fall inside a
step, or the initial lag may already contain the requested progress.

[Parity](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/Parity.agda) separates the two composites.
The upper layer observes zero and the odds. The lower layer visits the
evens. After zero, the pairs (1, 2), (3, 4), … keep making progress one
tick apart. The old rule starts at a simultaneous observation and asks
for a hit in a prefix-closed family. Both layers meet it (`layersLive`),
yet their path pullback fails it (`alignedFails`). Even the new rule
fails on that pullback (`exactFails`). Only zero is observed in common.
The staggered span supports both bounded and infinite liveness. A lag
witness alone cannot give a simultaneous observation for migration.

## A missing midpoint

[Skipped](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Counterexamples/Skipped.agda) proves that matching lengths alone do not suffice
in the partial-functor model. The middle chain has ranks 0, 1, 2. The bottom
chain has ranks 0, 2 and includes into the middle. The upper implementation
interprets just 0 and 1 by inclusion. Length is the difference of ranks.

* The lower layer delivers length 2 for every execution of length at least 2.
* The upper layer delivers length 1 for every execution of length at least 2,
  by cutting at 1.
* The path pullback observes only 0. Its length-2 execution has no observable
  prefix of positive abstract length (`fails`).

The staggered composite can pair the upper observation at 1 with the
lower one at 2, retaining the middle effect from 1 to 2.

Use `BoundedLiveness` with progress on both sides for the special case
where a single concrete progress transition must suffice.

For progress preservation the lower layer may choose a different progress transition.
In `progressFails` the upper layer can move to 1, but the lower layer
can only jump to 2, outside the upper domain. Top ranks are 0, 1, 1 in
this example. A sufficient repair is `Completeness` with progress as both
tests. The lower layer then realizes the requested transition exactly.
See `progressCompose` and `completeCompose`.

## Infinite runs

An [infinite trace](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Trace.agda) records the transition at
each step. Each $g_n$ must meet the concrete progress criterion. The
cumulative effect $f_n$ goes from the initial state to the state at
index $n$, with $f_0 = 1$ and $f_{n+1} = f_n \star g_n$.

```mermaid
flowchart LR
  X["x₀"] -->|"g₀"| A["x₁"]
  A -->|"g₁"| B["x₂"]
  B -->|"g₂"| D["x₃"]
  D -->|"g₃"| E["…"]
  X -->|"f₂"| B
  X -->|"f₃"| D
```

The [productive family](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Base.agda) expresses the
same extension one step at a time. Start with evidence that the
identity is acceptable. Given any acceptable $f$, productivity
supplies the dotted part of this commuting triangle.

```mermaid
flowchart LR
  X["x"] -->|"acceptable f"| Y["y"]
  Y -.->|"progress g"| Z["z"]
  X -.->|"acceptable f ⋆ g"| Z
```

[The two liveness proofs](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Trace.agda) use the diagrams
in opposite directions.

- Given a trace, `Occurs` makes an effect acceptable by exhibiting
  an index where the endpoint and cumulative effect agree with it.
  The index distinguishes repeated visits. Its successor supplies
  the next step.
- Given a rooted productive family, `Unfold.trace` iterates the
  supplied extension function. No choice axiom is needed.
  `Unfold.included` proves that each prefix is acceptable, so a hit
  on this trace gives a hit in the family.

The quantifiers matter. A family can contain other branches, so a
hit somewhere in it need not occur on a particular trace. A guarantee
for **every** family applies to the family of that very trace.

In the [composition proof](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Liveness/Properties.agda), each
acceptable middle effect comes with a concrete witness. The lower
layer proves this middle family productive. The upper layer selects
an acceptable middle effect witnessing abstract progress. Its concrete
witness then gives the composite hit.

For ordinary liveness the same proof applies to staggered observations.
`strong→live` derives ordinary liveness by completing the residual
and taking one fresh step. The combined effect makes progress by
`transˡ`.

## Earlier terminology

| Earlier drafts or code | Current term |
|---|---|
| fullness of the implementation, cofullness | local totality |
| strong completeness | totality and local totality, with convertibility studied separately |
| weak completeness | [prefix completeness](https://github.com/fare-patches/towers/blob/724515742729538ac6520704bfe48b5a99a01685/Towers/Completeness/Base.agda) |
| advancing, non-advancing | progress, stuttering |
| safe transition | simple transition |
| advance preservation | progress preservation |
| determined | locally injective |
| co-liveness | termination soundness |
| relevance | dead-end freedom |
| immediate progress | bounded liveness for the given progress criteria |

## Established names considered

These are comparisons for readers of the thesis. An equivalence with a
particular formalism requires specifying its transitions and observations.

| Term | Related terminology | Distinction here |
|---|---|---|
| implementation | refinement, data refinement | Implementations are first-class objects. |
| interpretation | abstraction function, retrieve function, refinement mapping, α | The functor carries effects and its domain can be restricted. |
| sound | partial correctness, safety | Soundness constrains concrete transitions between observable endpoints and their witnesses. |
| complete | simulation, open map, back condition | A request starts at a fixed representative and carries a simplicity constraint. |
| sound and complete | functional bisimulation, bounded morphism | Comparing the simple transitions in both directions also needs the interpretation to preserve simplicity. |
| observable | AG EF, home space, reachability | Recovery is relative to a specified implementation and budget. |
| strongly observable | refinement mapping, commit point | Compare the possible meanings after simple recovery. |
| live | divergence freedom, well-founded stuttering | The choice of progress predicates matters. |
| boundedly live | bounded response | A bound adds a finite test for violations. |
| progress-preserving for given tests | `ProgressPreservationFor` | If the abstract test can be met, some observed transition meets both tests. |
| progress-preserving | relative deadlock freedom in Event-B | An available abstract move need not be the one realized. |
| progress, stuttering | visible and internal actions, TLA stuttering | The designation applies to arbitrary transitions, including composites. |
| dead-end-free | dead ends in planning, failures refinement | An escape must exist after each prefix. A run may still ignore it. |
| lock-step | lock-step simulation in CompCert | Reserve this for a step-to-step condition. |

One way to compare with abstract interpretation is to restrict to sets of
successors. Mapping concrete successors to abstract successors gives one
inclusion when the interpretation preserves the chosen transition test.
Lifting each requested successor gives the other inclusion. Equality of
these sets forgets which effects and witnesses realized a successor.

# Why Towers of Implementation?


## Introduction

### Thesis

* Save tokens as you reason

* Manage yet-unreachable complexity

* Make software and AI decisions explainable

* Integrate Human, AI and Algorithmic processes

* ... by Making Levels of Discourses Navigable

### Plan

* Safety: finding solutions you can trust

* Towers: robust discourse on many levels

* Reflection: better system architecture
[[for Humans, AIs, Algorithms]]

## System Safety

### Why Current Systems Fail

* Not (well) formalized -- cannot reason (precisely) to assess trust

* Hallucinations -- agents not grounded in reality
 [[ Humans, AIs, Algorithms ]]

* Proofs disconnected -- models do not connect to implementations

* No debugging -- One-way (code) generation, no explanation

* Combinatorial Explosion -- when dealing formally with many aspects

### What If?

* Could generate trust through proofs of properties that matter?

* Verification workflow could catch hallucinations?

* Each level of discourse safely connected to those above and below?

* Each level observable, explainable in terms of the level above?

* Only have to deal with the aspects that matter to the issue at hand?

## Towers of Implementation

### Towers by Example

[[[
Diagrams: User Interaction to Specification to Developer Program to HLL to IR to LLL to Machine Code to actual CPU to VHDL to transistors to QM to reality.

Each diagram increases complexity by adding one node,
sometimes below, above, or in-between existing levels.
]]]

### The Towers Approach

* Decompose human and machine activities in levels of abstraction.

* View, discuss and fix each issue at the most meaningful level.

* Maintain semantic alignment between levels with formal methods.

* Navigate levels not just during design, but during execution.

* All the way from informal management to automated implementation.

### Increase AI (and Human) Safety

* Explainable Proofs -- Formalize Each Property at its Level

* Semantic Grounding -- Prevent Hallucinations

* Airtight Verification -- Prevent Semantic Leaks Between Levels

* Debugging Enabled -- Analyze Each Issue At The Right Level

* Complexity Managed -- Avoid Combinatorial Explosion

## Levels of Discourse

### Discourse at too low-level

* Wanting to talk about a tree, must do it in terms of cells.

* Drowning in details.

* Expensive: more words or tokens to say anything.

* Make insight as to what is happening harder.

* The mind boggles.

### Discourse at too high-level

* Wanting to talk about a tree, must do it in terms of forest.

* Can't even see the details you care about.

* Inexpressive: Too abstract to matter.

* Make insight as to what is happening impossible.

* The mind is blinded.

### Discourse at the right level

* Wanting to talk about a tree, talk about the tree.

* Speak exactly of the details that matter, neither too high nor too low.

* Cheap and Expressive: interact with levels below and above.

* The right insight for justifying the decision to take.

* The mind (Human or AI) is maximally enabled.

### Adjustable Discourse Level

* Each level allows formal reasoning

* Maintain mapping between levels

* Observability: Climb levels up *at runtime*

* Dynamically Adjust to the Right Level

* Integrates human, AI and Algorithmic processes

### Continuous Debuggability with Observability

* Consistently Dive into the System and Back

* Each Level, Each Link Explainable

* Safely Refactor Automated Agent Hierarchies

* Dynamic Evolution vs Static Command-and-Control

* Adaptability to Context

## Application to Entire Organizations

### Application to Hierarchical Human Organizations

* Managers divide their task in parts, each with its subgoal

* Each part delegated to subordinates who refine and execute

* Each layer implements higher-level goals, specifies lower-level execution

* “Implementation” requirements are Semantic Alignment

* “Observability” enables deep dive, diagnosis, continuous improvement

### Application to Hierarchical AI Agents: Same, but...

* Humans: Expensive social/economic/legal enforcement.

* AIs: Cheap alignment through training, verification, selection.

* Humans: Deeper, Tighter Real-World Feedback.

* AIs: can afford deeper, tighter formal verification.

* AIs adapt faster—also diverge faster, especially at scale.

### Application to Algorithmic Agents: samer

* Algorithms: systematically correct or incorrect, vulnerable

* Algorithms: alignment through careful specification, design

* Algorithms: static, no feedback—until externally upgraded

* Algorithms: at scale, *require* formal verification

* Algorithms: no adaptation, no divergence, scales most of all

### Same Implementations Across Formalisms

* Managerial hierarchies and PKIs

* Gantt charts, Petri nets, ...

* Human, AI, Robotic or Algorithmic workflows.

* Formal Specifications, logical models

* Executable code, physical models
