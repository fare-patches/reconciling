The Semantics of Reflective Systems, as applied to Building Distributed Systems
===============================================================================

Note en français
----------------

Ceci est mon travail inachevé (commencé en 1998) pour obtenir
une Thèse de Doctorat à l'École Nationale Supérieure des Télécommunications
(depuis renommée Telecom-Paris).

Titre français: La Sémantique des Systèmes Réflexifs,
appliquée à la construction de systèmes répartis


Presentations
-------------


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
Compiling to HTML additionally needs `hevea`.


Compile
-------

	make links
	make dvi
	make ps
	make pdf	# build/thesis.pdf, with pdflatex (`make pdf-dvips` for the dvips route)
	make html


Use
---

view with:

	xdvi thesis.dvi
	gv thesis.ps
	acroread thesis.pdf
	$BROWSER thesis.html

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
	make thesis.html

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

* One way would be to keep using PSTricks.
  The main problem is to get the bounding box right to prevent cropping.
  The Right Way(tm) would be to build an abstract interpreter in Lisp.
  But this is very difficult, and we might as well use cl-pdf.
  Maybe use an imagen-like going-through-raster way of finding the BBox
  (calibrating through a special rectangle of known color),
  all the while keeping a vector output. (Use ps2eps.)
  Another problem is to make sure that we can use fonts and symbols
  without having to insert a new copy of PDF font data each time.

* If finding the bounding box from Lisp is too tricky, one way could be
  to migrate from PSTricks to cl-pdf, then use pdftops to get EPSF then PNG.

* I've been told to try pdftricks (in CTAN), that works a bit like imagen,
  but it fails because of BBox problems.
	http://www.river-valley.com/download/pdftricks-1.15.tar.gz

* Finally, we could use an imagen-like mechanism to extract
  a hi-res raster image from each figure, whence both the PDF
  and a PNG bitmap for hevea would be generated.

* Because all the image format conversions are costly,
  implement a dependency system in Lisp,
  with a side lisp database (serialized through write/read)
  of what file was created from what sources.
  This also allows to get rid of the slow global imagen.

* Copping out of this mess: instead of trying to make urls clickable,
  we use ps2pdf, and add a clickable web symbol before the breakable url.
  This technique requires a hack to avoid the hyperref-adulterated \url.

* Actually formalize our first-class implementations using Category Theory.
    http://mathoverflow.net/questions/152497/formalizations-of-category-theory-in-proof-assistants
    https://github.com/jwiegley/category-theory

* Publish videos:
    /home/fare/DL/videos/fare/Faré Rideau - First-class implementations-heU8NyX5Hus.mp4


Done
----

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
