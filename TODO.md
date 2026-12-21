# Thesis revision notes

The reader edition hides the short reminders in the source. See the [build instructions](README.md#compile) for the annotated edition. The headings below expand the longer notes, grouped by source file. Short citation reminders remain in place. Notes marked as background preserve the reasoning behind changes already made.

## [Semantics](10-semantics.tex)

### Compare refinement in the Vienna Development Method

Expand on refinements? See also the Vienna Development Method
(<https://en.wikipedia.org/wiki/Vienna_Development_Method>).

### Which adjunction recovers the compiled program?

Specify which adjoint to the interpretation on O is meant
and what ensures that interpreting the compiled program recovers
the given program. An adjunction alone need not give this round trip.

### Separate correctness of answers from availability and progress

Who decides what counts as a sound implementation? Which computations must be supported, under what assumptions, and at what cost?
Some form of interpretability is essential. What does a correct answer buy
the user if no input can be realized, or if no answer can ever be observed?
For example, a debugger may only have to resume from designated safe points,
yet have to report a consistent state within a bounded number of steps
after an interrupt. Specify the corresponding restrictions on realizability
and observability. A user may also require liveness, perhaps in the form
of bounded progress preservation. State which guarantee is needed and
check the hypotheses relating these notions. Keep the narrower safety
claim about answers actually obtained distinct from the whole contract,
which may include liveness.

### Check which proofs require unique endpoint witnesses

Audit the use of the partial functor throughout the chapter. The table now distinguishes the four grades. Which arguments require the concrete state to determine its witness, and which need only agreement on the abstract effect?

### Review the names of the interpretability grades

Give existence full standing as a specification in its own right.
For each use of soundness, ask whether some explanation suffices,
whether we must produce one, or whether we must recover a previous one.
A choice of lift (`SplitFull` in Towers) supplies evidence even
when different lifts disagree. Conversely, when all lifts agree on the
abstract transition we can compute it without choosing a lift.
Consider calling existence “interpretability” and the current ordinary
case “determinate interpretability”. Check which grade each proof and
protocol uses before changing the terminology.

### Specify which effects the observer needs to distinguish

Parameterize the question by what the reflective computation
wants to know. Given a functor $q:A \to B$, replace $\phi$ by $q\circ\phi$.
For parallel witness transitions $t,u$ with $j(t)=j(u)$, we may have
$q(\phi(t))=q(\phi(u))$ even though $\phi(t)\ne\phi(u)$.
With existence, agreement after projection for every such pair gives
determinacy at the coarser level. Work out the case where only the net
transfer matters. What can a later audit still recover from that answer?

### Compare the costs of logging and reconstruction

Explain the motivation for reflection. A running program may only
need the abstract result of a transition. A metaprogram migrating it
may also consult a witness that locates the live variables of an inlined
call. Strong interpretability can spare us a separate record of such
witnesses given the concrete transition between safe points. Compare the
costs of maintaining a suitable representation, saving the witnesses
and reconstructing them on demand.

### Check the comparison with the 1999 definition

Compare these hypotheses with the definition in `Rideau1999`
before claiming equivalence.

### Characterize maps that extend the observable domain

For sound spans S and T over the same A and C, does a span map $S \to T$
embed observable states and be fully faithful? Characterize such maps as
extensions of the observable domain in C that agree with the interpretation
on the old states and transitions, keeping the paths witnessing agreement.
Check whether “refinement” fits, with an example where T makes a hidden state
observable without changing C or the meaning of any observable transition.

### Compare strong realizability with open maps

Cite Joyal, Nielsen and Winskel 1996: open maps, functors with a path-lifting
property akin to strong realizability.

### Look for prior work on weak realizability

Discuss related work for weak realizability: we know of no established notion
where the caller fixes a direction and the implementation may overshoot.

### Check which properties of length the argument uses

Relate real lengths to Towers.Progress.Measure. ProgressMeasure
uses natural numbers, assigns zero to identities and never decreases
under extension on either side. Subadditivity alone allows a decrease.

### State the hypothesis relating bounded liveness to liveness

State the LongEnough hypothesis of $\mathit{boundedLive}\to\mathit{live}$ in
Towers.Liveness.Bounds.Properties. Positive real steps of lengths
1/2, 1/4, ... can run forever without reaching a threshold of 1.

### Which safe points must a trace preserve?

Compare atomic steps with the traces used by StrongTraceLiveness
in Towers.Liveness.Trace.
A trace may group several progressing steps into one and skip the only
safe point. Which boundaries must remain visible?

### Separate the bounded and measured forms of strong liveness

Separate BoundedStrongLiveness from MeasuredStrongLiveness here.
The former counts steps. To use $\mathit{measured}\to\mathit{counted}$, show that some fixed
number of progressing steps always reaches the required measure.

### Compare strong step preservation with simulations

Discuss related work for (bounded) strong step preservation: lock-step simulation,
Lipton's reduction of concrete step sequences to atomic abstract steps (Lipton1975).

### Check the contraposition for stuttering prefixes

Rework this contraposition against Towers.Progress.Base.
TerminationSoundness covers every prefix, including stuttering ones,
and requires a terminal abstract meaning at the endpoint. The proposed
condition misses even an unobservable terminal reached from a state
whose meaning was already terminal.

### Compare termination soundness with termination preservation

Discuss related work for termination soundness: termination-preserving
and termination-sensitive refinement; preservation of termination in CompCert.

### Formalize relevance for interacting computations

Formalize relevance: it needs products of computations with shared transitions
(pullbacks), which the Agda model does not have yet (it has plain products only),
and a model of authority.

### Distinguish reaching a target from realizing a transition

Compare with Towers.Realizability.Base. Matching the target alone
can select a different transition with different effects. Strong Realizability
also lifts the requested transition and covers non-progressing requests.

### Specify both tests in the progress composition proof

Spell out both tests in progressCompose (Towers.Progress.Properties).
The chosen lift of a progressing transition must itself make progress.

### Compare bounded observation with interrupt latency

Discuss related work for bounded observability: interrupt and preemption latency,
bounded time to safe points in real-time garbage collectors.

### Check the dependence on the two legs

Revisit which legs these properties depend on.
Soundness concerns j, and liveness also tests progress in A via the other leg.

### Connect this example to fault tolerance

Explain how this example can model fault tolerance. Link to the section
on fault tolerance once it exists. Give other applications of inclusion
of implementations.

### Compare marked histories with independent crossings

**Background.** The chapter now derives both crossings from one history. Keep the independent pair only for results that really need separate spans.

### State the set hypothesis for embeddings of marked points

Distinguish the two inclusions into $W$ from the concrete legs.
Both inclusions are fully faithful by construction. Unique endpoints
make the maps on objects injective within each kind, since equal history
witnesses project to equal concrete states. When the objects of $W$
form a set, both inclusions are thus full embeddings, in particular under
strong interpretability. Explain the set hypothesis in Cubical Agda.
Recovering an equality need not recover a particular path.

### Distinguish identity runs from changes of witness

Derive both mixed correspondences from history arrows.
For $r$ in $R$ and $o$ in $O$, retain the arrow $t:i_R r \to i_O o$
and the evidence that $j(t)=f$ and $\phi(t)=h$. Treat the reverse
excursion similarly. A concrete identity can account for a nonidentity
abstract effect between distinct witnesses. Functors preserve the
identity of a witness. Any demand that a switch be invisible to a
particular observer needs a separate specification.

### Compare the categorical accounts of mixed transitions

**Background.** The footnote gives the references. For a fuller comparison,
tag the selected points by their roles, copying a shared point once
for each role. For sets of points compare the spans of transitions
over the indiscrete category on two objects `Niefield2010`
with the distributor presentation `Benabou2000`.
Compare the alternating compositions with Morita
contexts `ElKaoutit2008,Lack2014`. Explain which data the two
projections to $A$ and $C$ add and what changes for general object types.

### Check the symmetry of excursions and budgets

**Background.** The debugger example works in both directions.
One advantage of taking spans as primitive surprised me by its extent.
How much of the theory of implementations depends on knowing
which computation is abstract and which concrete?
Consider a debugger that observes the state of a suspended machine,
executes a loop in the source interpreter, then realizes the resulting
state back on the machine. What machine transition accounts for
the whole excursion? Now start in the interpreter, hand the loop
to the machine, then observe the result. What source transition
accounts for the whole excursion?
In either case we go from home to away, perform a transition away,
and come home. The choice of home tells us which question we are asking.
Even the proof that bounds on excursions compose through a tower
does double duty. Exchange the computations, take the layers in
the opposite order, and exchange the two slack budgets.
What we had to allow for on the way out we must now allow for
on the way home. Time still goes forward throughout.
The same symmetry applies to one-way trips and to round trips
where we ask to come straight back.
Why was this so easy to miss? Starting with a partial functor
from $C$ to $A$ builds in the requirement that the leg into $C$
be a full embedding. In the two derived spans this is the left leg
of $O$ and the right leg of $R$. Reversing these partial functors would
require the corresponding legs into $A$ to be full embeddings,
which we have no reason to expect.
Interpretability in Towers asks a directional question.
Given this way to realize the input and this way to observe the result,
does every concrete transition in between admit an abstract interpretation?
That is weak interpretability. Ordinary interpretability additionally
requires the abstract answer to be unique, even when the evidence is not.
Faithful interpretability makes the evidence unique too.
So far we have supplied the realization and observation witnesses.
Strong interpretability additionally requires each concrete state
to admit at most one realization and at most one observation.
They need not designate the same abstract state.
For the strong grade under skew composition we also require *unique slack*.
Fix the tests for observation and realization in each layer.
From any concrete state, there is at most one admissible way forward
to an observation and at most one admissible way back to a realization.
Each choice includes the safe point witness, the transition and evidence
that it meets the budget. Looking back does not require undoing any work.
Existence is a separate question.
A concrete computation can do internal work whose abstract interpretation
is the identity. Reversing the question would require the abstract
identity to determine just which internal work took place.
With spans we can prove the symmetric properties once and impose
interpretability separately in the direction we need.

### Draw the four equations for stacking histories

Explain how stacking preserves the common history.
Pair the layer histories with the directed middle slack at each endpoint.
Draw the two ordinary commuting squares and the two mixed equations
of `Fits`. Show how all eight triples of endpoint kinds compose,
counting shared slack once without reversing it. Relate the resulting
mixed arrows to the old composite correspondence by the isomorphisms
in `Towers.Skew.Coherence.Correspondence`. Retain the middle
transition evidence even when several explanations are possible.

### Expand the proof of composition for each grade

Explain the composition proof in Towers.Skew.Interpretability.
For a fixed realization and observation of the stack, first interpret
the machine transition as bytecode. Prepend the realization slack and
append the observation slack. Interpret the resulting bytecode transition
as source. Both slack transitions are already fixed, so agreement on the bytecode
transition suffices for agreement on the source transition.
For faithful interpretability the lower layer also determines the evidence
for the bytecode transition. The upper layer then determines the evidence
for the source transition. Together these give the unique evidence for
the stack. Weak, ordinary and faithful interpretability thus compose.
With a shared span and its induced correspondence, these properties
recover their aligned definitions. For strong interpretability we
also specialize both tests to identity slack. Aligned composition
matches safe points directly. Once the concrete state determines
the witness, the identity supplies the only possible transition.
Thus the extra uniqueness requirement follows from the others,
and strong interpretability reduces to full embedding of $j$.
Contrast two identity layers on a flag that can be set but never cleared.
If the observation slack may set the flag, the same unset machine flag can
be reported as unset or set. Thus requiring full embeddings of both
concrete legs fails to compose under unrestricted slack.
Discuss separately what ensures compatibility of successive observations
when the observation witnesses vary.

### Characterize when the lower witness determines the slack

Explain why strong interpretability under skew composition needs unique slack even when
both layers are aligned. Allowing either observation in the flag
example violates this hypothesis on the upper layer.
In the flag example the stack retains faithful interpretability,
but the unset flag does not tell us which observation we made.
The observation witness records whether the slack sets the flag.
When the lower layer has unique endpoint witnesses, the stack has
unique endpoint witnesses exactly when each lower witness has at
most one extension in its direction. An extension includes
the slack, evidence that it meets its budget and the upper witness.
Explain what the caller can retain when several extensions are possible.

### Compare exact and skew composition

Develop excursions and their composition, explain what
permits resumption after observation, and compare the exact and skew
composition laws. Give an example with no common safe point.

## [Protocol](20-protocol.tex)

### Identify where the protocol needs decidable progress

Distinguish the executable decision procedure assumed here from
Towers.Progress.Base, where isProgress need not be decidable.

### When does a receipt suffice as evidence?

Ask in what sense an effect has already been reflected into
the environment. A bank has credited the recipient. To resume service
we might query the balance and keep no local witness of the transfer.
To settle a dispute, the very fact that money changed hands may be
why we want an independent audit trail. Which account can the observer
read, how long does it persist, and whose account will the parties trust?
A balance alone cannot distinguish a payment followed by a refund
from no payment at all. Distinguish inspecting evidence from repeating
an effect when replaying a computation.

### Identify which witnesses each protocol must retain

Relate this protocol to the grades of interpretability in
[Soundness](10-semantics.tex). Fix the witnesses for both safe points.
Weak interpretability asserts that some witness explains the run.
Even if the witness describes a log, its mere existence supplies
neither a chosen explanation nor a stored record.
Ordinary interpretability lets the debugger recover the abstract
transition without reconstructing a particular log.
Faithful interpretability determines the witness itself for fixed
endpoints. Say what the witness records before claiming we can
reconstruct a physical log.
Strong interpretability also lets us recover the endpoint witnesses
from the concrete safe points, as the partial functor in the protocol assumes.
A reflective debugger might use the log to change the running implementation.
Compare the cost of recording it with the costs of maintaining enough
information to reconstruct it and doing so on demand.
Say who supplies the endpoint witnesses
when the protocol works without that assumption.
Distinguish these requirements from termination soundness.

### Distinguish choosing an order from committing to it

Separate the choice of an explanation from the promise to
stand by it. Two overlapping writes store 1 and 2 in a register.
Both have returned. Either order may explain the history so far.
A subsequent read of 1 with no intervening write rules out placing
the write of 2 last. A debugger that reported that order would have to retract it, even if it kept a perfect record of its report.
Compare the existence of a legal sequential explanation respecting
real-time precedence `Herlihy1990` with a prefix-preserving
choice of such explanations `Golab2011`. Spell out the treatment
of pending operations and per-process histories before claiming a
formal correspondence. Strong interpretability in Towers concerns
recoverability, a different question.

### When can an observer extend a chosen history?

Work out the protocol of a persistent observer in
[Skew Implementations](10-semantics.tex). Saving the abstract transition
records the effect we announced. Saving the full answer also records
how we justified it. A history in $W$ composes at matching witnesses.
After an observation, what supplies the next $O\to O$ interval or
the $O\to R$ bridge before another $R\to O$ excursion?
Existence of explanations for individual excursions does not by
itself supply a continuation. Compare logging the choices with
recomputing them when several observers must agree.

### Specify what the two implementation operations witness

Identify what `try-implement-∙` and `implement-∙` witness.
We have no name for this property yet.
Their real reflective content needs a notion of computation with staging,
where one computation evaluates the representations of another.

### Compare the executable test with trace liveness

Reconcile live with TraceLiveness in Towers.Liveness.Trace.
Which transition is observed? Here h interprets f, leaving g unused.
Account for the initial slack and the residual in the protocol.

### Describe the mechanized proof of dead-end freedom

Update the status of DeadEndFreedom. Towers.Progress.Base defines
it and Towers.Progress.Properties uses ProgressOrEnabled to derive it
from observability and progress preservation. Explain what to extract.

### Check the binder and both progress conditions

Restore the missing binder for $a''$ and require Concrete.isProgress g
as well as Abstract.isProgress h, as in ProgressPreservationFor.
Explain when the choice of g can ignore the abstract input f.

### Relate stuttering to the test on the final steps

Identify stuttering as one choice of the simple suffix test in
Towers.Observation.Base. Justify choosing g from $c'$ alone below.
ObservabilityFrom also receives the starting observation and prefix.

### Compose the original run with the recovery transition

Fix `&observe.⇒` below. Compose `&observable` applied to the endpoint
of f with f. `&observe.∙` returns a state, not a transition.

### State which observation policies the protocol supports

Replace this forecast with the parameters of RestrictedObservability,
BoundedObservability and DeterministicObservability in Towers.Observation.Base.
No minimality condition there requires the nearest safe point.

### Compare the precision needed by different clients

Let the client of reflection specify the precision it needs.
Compare a monitor asking for a net balance change, a debugger asking
which payments occurred, a client requiring some linearization, and
an auditor asking which order we previously reported and why.
Which applications care about a sequential order at all?
For each, identify what the client can forget, what it can recover
from the machine or the environment, and what it must arrange to
record before switching implementations. Relate these choices to
the projection $q$ in [Soundness](10-semantics.tex).

## [Application](30-application.tex)

### Check the reference on ornaments

Cite Conor McBride's 2010 paper on Ornaments
  or this 2013 follow-up: https://arxiv.org/pdf/1212.3806.pdf

### Compare logging policies for a payment retry and an audit

Use the same payment to compare three logging policies.
A balance monitor can read the effect at the bank. A retry after a
lost reply needs to know whether this particular request took effect.
An auditor may want both the bank's receipt and our own trail linking
the authorization to the request. Which witness, if any, must we save
locally in each case? Explain why enabling a more detailed trace after
a dispute cannot recover distinctions already lost by every observer.

## [Conclusion](50-conclusion.tex)

### Complete the survey of related work

Fill in sections about related works, with relevant citations,
particularly for works not mentioned in previous chapters, and/or of wider relevance.

## [Formalisms](60-formalisms.tex)

### Set notation for nodes and arrows

Naming conventions for nodes... for arrows... for set elements...

### Explain diagram orientation

Vertical bottom up direction as going from concrete to abstraction...
Horizontal left to right direction as evolution in time from past to future...
Multiple possible future as branches
(might be thought of in a third dimension)...
examples from actual diagrams with backlinks...

## [Bootstrap](70-bootstrap.tex)

### Citer les travaux sur l’amorçage

Citer notamment les travaux de
Jacques Pitrat `Pitrat1990`
et Jean-Luc Dormoy `Dormoy`;
le Dragon Book fait remonter au milieu des années 50 la notion d'amorçage,
avec les premiers compilateurs, et cite `Strong58`;
les diagrammes en T sont attribués à `Bratman61`.

## [Languages](90-languages.tex)

### Explain how patterns represent objects

These patterns can express objects in arbitrary computation categories;
any pattern is statically tied to its defining category,
and dynamically mapped into lower-level resources in a well-founded way.

As an example of meta-programming features,
the language will later be extended with logic programming
and declarative features.

`hak`

### Describe partial evaluation of patterns

Partial evaluation of patterns by the rewrite system
as a way to compile the symbolic assembly pattern matcher
into an efficient binary assembler.

Constraint solver to optimize relative location of segments,
their content (when multiple options are available),
their encoding (when some can be uncompressed or compressed,
swapped in or out, compiled in or out), etc.
With respect to size constraints,
processor mode available for decoding,
cache conflict avoidance, etc.
