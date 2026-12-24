Reconciling Semantics and Reflection
====================================

Formalisms, Protocols, Applications and Architecture: my unfinished thesis.

Read the latest PDF at <http://fare.tunes.org/tmp/phd/thesis.pdf>.

The theory of implementations of its formal chapters is mechanized in Cubical Agda
in [Towers](https://github.com/fare/towers).

Note en français
----------------

Ceci est mon travail inachevé (commencé en 1998) pour obtenir
une Thèse de Doctorat à l'École Nationale Supérieure des Télécommunications
(depuis renommée Telecom-Paris).

Titre français: La Sémantique des Systèmes Réflexifs,
appliquée à la construction de systèmes répartis


Papers and Presentations
------------------------

* [Creators, Turtles and Puppeteers: Three Axes of Runtime Reflection for Simpler, Safer Computing](https://arxiv.org/abs/2612.24412), 2026.
* [Climbing Up the Semantic Tower — at Runtime](https://github.com/fare/climbing),
  Off the Beaten Track workshop at POPL 2018.
* Talks at BostonHaskell (May 2016, <https://youtu.be/heU8NyX5Hus>),
  Lisp NYC (March 2017) and LambdaConf 2018 (<https://youtu.be/fH51qhI3hq0>).


License
-------

The source code of this document is available under the bugroff license
	http://tunes.org/legalese/bugroff.html


Download
--------

You can get this code with git using:

	git clone https://github.com/fare/reconciling

The repository is self-contained: the style files and bibliography that
used to come from `fare/texstuff/`, and the rules that used to come from
`fare/Rules.make`, are included.

The bibliography is in `thesis.bib`, which holds exactly the works cited,
each with a meaningful note, keyed `Name2099` and sorted by year then key.
Works not cited yet are in `extra.bib`: move an entry over when citing it.


Dependencies
------------

Building the figures needs [sbcl](http://sbcl.org/),
[cl-launch](https://cliki.net/cl-launch), and the Lisp libraries
`fare-utils` and `alexandria` (from Quicklisp, or anywhere ASDF finds them:
run `make CLFLAGS=` to use ASDF alone, without Quicklisp).
The TeX side needs TeX Live with `tikz` (PGF), `hyperref`, `url`,
`aeguill`, `textgreek`, `stmaryrd`, `marvosym` and `breakurl`,
and `pdflatex` (or `dvips` and `ps2pdf` for `make pdf-dvips`).
SLaTeX (part of Racket) is optional; it is only used by a disabled appendix.

Fonts
-----

Use a recent LaTeX kernel with `\DeclareFontFamilySubstitution`.
The thesis keeps the Computer Modern text metrics provided by `ae`
through `aeguill`. [common.sty](common.sty) selects Computer Modern Roman
for TS1 symbols such as list bullets and logical negation in Agda listings.
Install CM-Super (Debian package `cm-super`) with its font maps enabled
so pdfLaTeX can embed scalable Type 1 outlines for these symbols.

After building, run `pdffonts build/thesis.pdf` (from Poppler).
Check that every row has `yes` under `emb` and that no Type 3 bitmap
fonts appear. For reproducible builds, use the same TeX Live release
and font packages. The PDF reader uses the embedded fonts.


Compile
-------

	make links
	make dvi
	make ps
	make pdf	# build/thesis.pdf, with pdflatex (`make pdf-dvips` for the dvips route)
	make figures	# each figure as build/fig/NAME.pdf and build/fig/NAME.svg

Use `make figures FIGURES="observability liveness"` to select some figures.
This needs `pdfinfo` and `pdftocairo`, from poppler-utils.


The default PDF hides editorial reminders. Longer notes live in
[TODO.md](TODO.md). To see the short reminders, change
`\showtodosfalse` to `\showtodostrue` in `fare.sty` and rebuild, or run
the following from the repository root after `make pdf`. The subshell
uses a separate directory so the two editions keep independent page
numbers and cross-references.

```sh
(
  set -e
  mkdir -p build/annotated
  cp *.tex *.sty thesis.bib build/out.tex build/version.tex build/annotated/
  cd build/annotated
  typeset_thesis() {
    pdflatex -halt-on-error -interaction=nonstopmode -jobname=thesis '\def\ShowTodos{1}\input{thesis.tex}'
  }
  typeset_thesis
  bibtex thesis
  typeset_thesis
  typeset_thesis
  typeset_thesis
)
```

The annotated PDF is `build/annotated/thesis.pdf`.

Use
---

view with:

	xdvi thesis.dvi
	gv thesis.ps
	acroread thesis.pdf

print with:

	lpr thesis.ps


Troubleshooting
---------------

If you get an out-of-resource in LaTeX, then reconfigure your TeX installation
so it has bigger sizes -- particularly `main_memory` in `texmf.cnf`. YMMV, but,
for instance, in Debian's TeXlive you edit a file in `/etc/texmf/texmf.d/`,
for instance `/etc/texmf/texmf.d/95NonPath`, then run `update-texmf`.
Double relevant sizes, and run (as root):

	/usr/sbin/texconfig init

If you experience any problem compiling this document, contact me:

	Francois-Rene Rideau <fare@tunes.org>

If I'm unavailable, you might try to checkout from git a version
that matches the date of most recent file in the document.
Also, when I'm done writing the thesis, I ought to package the sources
and into a `.tar.bz2` archive, next to the resulting printable versions.


Modification
------------

The main LaTeX file is `thesis.tex` -- see how it includes other files.

Before you build anything, you must import my own stuff in this directory with:

	make links


Then, you can:

	make thesis.pdf

See `Makefile` for building mechanisms.


TO DO
-----

* Fix the URL hyphenation => go back to pdflatex using pdftricks!?
  (or stop using clickable URLs, or make them a dot after the URL text)

* Integrate data from the following files::

    ~/fare/reflexion/Reflexion.tex      141902 2000-10-29 => sem, arch
    ~/fare/reflexion/architecture1.tex   49191 2002-12-03
    ~/fare/reflexion/rndlc.tex           76593 2002-12-08 => sem/refl
    ~/fare/ToDo/aboutR                   68694 2000-11-11
    ~/fare/ToDo/misc                    143054 2000-10-29
    ~/fare/notes/research-summary.txt     7026 2003-01-09

* Write code that runs!

* Copping out of this mess: instead of trying to make urls clickable,
  we use ps2pdf, and add a clickable web symbol before the breakable url.
  This technique requires a hack to avoid the hyperref-adulterated \url.

* Publish videos:
    /home/fare/DL/videos/fare/Faré Rideau - First-class implementations-heU8NyX5Hus.mp4


Done
----

* Formalized implementations and their properties using category theory,
  in Cubical Agda: see [Towers](https://github.com/fare/towers).

* Figures are drawn with TikZ from diagram-db.lisp, so the PDF builds
  directly with pdflatex: no PSTricks, bounding boxes or image conversion.

* Get PDF to grok both clickable urls and PSTricks figures at the same time!

* Already integrated data from the following files:

    ~/fare/reflexion/Reflection.tex         11105 2000-08-28
    ~/fare/reflexion/architecture2.tex       7953 2000-04-11
    ~/fare/reflexion/implement1.tex         63292 2002-02-17
    ~/fare/reflexion/implement2.tex          3221 2000-10-29
    ~/fare/reflexion/implement3.tex          3803 1999-06-19

* Might still have marginally useful data:

    ~/fare/reflexion/gaga.tex               24793 2000-05-29 => GC bootstrap
    ~/fare/reflexion/NDFPeqLP.tex           43533 1999-06-19 => ND
