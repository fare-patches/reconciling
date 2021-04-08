all:	v
fig:	tv
html:	build/thesis.html build/toc.html imagen
dvi:	build/thesis.dvi
xdvi:	build/thesis.xdvi
ps:	build/thesis.ps
pdf:	build/thesis.pdf
pdf2:	build/pdfthesis.pdf
x:	thesis.x
v:	thesis.v
a:	thesis.acro
W:	thesis.W
K:	thesis.K
tps:	build/test.ps
tx:	test.x
tv:	test.v

.PHONY:		html dvi ps pdf pdf2 x v a xdvi W K WC tps tx fig \
	build/thesis.x build/thesis.acro build/thesis.W build/thesis.K \
	links imagen \
	target.dir

ifeq "Rules.make" "$(wildcard Rules.make)"
include Rules.make
else
ifeq "../Rules.make" "$(wildcard ../Rules.make)"
include ../Rules.make
else
ERROR! Missing file Rules.make -- cannot proceed !!!
endif
endif

LATEX = latex
PDFLATEX = pdflatex # --shell-escape
TEXLINKS = fare.bib fare.sty faretex.sty farepst.sty
FILES_TO_CLEAN = out.tex *.image.tex *-fig*.tex .*.tex \
		*.haux *.out *.log *.brf *.gif *.png *.tmp tmp.*
#export TEXINPUTS := .:../texstuff//:/usr/local/share/texmf//:
ifeq "imagen" "$(wildcard imagen)"
IMAGEN = ../imagen
else
IMAGEN = imagen
endif
CL = cl-launch -l sbcl -S "$$PWD:"

cleaner:
	-@$(RM) $(wildcard \
		*.pdf *.ps *.html \
		fig/*.eps fig/*.pdf fig/*.gif fig/*.bak \
		build/*.out \
		.Z*)

links: build.dir
	for i in $(TEXLINKS) ; do ln -sf ../../texstuff/$$i build/ ; done ; \
	for i in *.* ; do ln -sf ../$$i build/ ; done ; \
	ln -sf $(FARE)/src/racket/plt/pkgs/slatex/slatex.sty build/
#	-ln -sf pdftricks/pdftricks.sty build/

#common: contents.tex bibliography.tex abstract.tex resume.tex
COMMONTEX = build/farepst.sty build/faretex.sty build/faretex.sty build/fare.sty \
	build/fare.bib build/out.tex
FRENCHTEX = fr/these.tex fr/these.sty fr/these.tex fr/fr.tex \
	fr/couverture.tex \
	fr/introduction.tex fr/conclusion.tex \
	fr/semantique.tex fr/architecture.tex \
	fr/amorcage.tex fr/repartition.tex \
	fr/appendicea.tex \
	$(COMMONTEX)
ENGLISHTEX = thesis.tex \
	00-front.tex 01-abstract.tex 02-resume.tex 03-contents.tex \
	05-introduction.tex 10-semantics.tex 20-protocol.tex \
	30-application.tex 40-architecture.tex 50-conclusion.tex \
	60-formalisms.tex 70-bootstrap.tex 80-distribution.tex 90-languages.tex \
	99-bibliography.tex \
	$(COMMONTEX)

build/thesis.dvi: $(ENGLISHTEX) common.sty build/version.tex
	-cd build && \
	echo "Première compilation (thesis)" ; \
	slatex -n thesis.tex ; \
	$(LATEX) thesis.tex ; \
	grep -q "Warning: Citation" thesis.log && \
	echo "Making thesis.bbl" && bibtex thesis || : ; \
	grep -q "Rerun to get" thesis.log && \
	echo "Deuxième compilation" && $(LATEX) thesis.tex ; \
	grep -q "Rerun to get" thesis.log && \
	echo "Troisième compilation" && $(LATEX) thesis.tex

pdfthesis.pdf: $(ENGLISHTEX) common.sty build/version.tex
	-cd build ; \
	ln -sf thesis.tex pdfthesis.tex ; \
	echo "Première compilation (pdfthesis)" ; \
	slatex -n pdfthesis.tex ; \
	$(PDFLATEX) pdfthesis.tex ; \
	grep -q "Warning: Citation" pdfthesis.log && \
	echo "Making pdfthesis.bbl" && bibtex pdfthesis || : ; \
	grep -q "Warning: Citation" pdfthesis.log && \
	grep -q "Rerun to get" pdfthesis.log && \
	echo "Deuxième compilation" && $(PDFLATEX) pdfthesis.tex ; \
	grep -q "Rerun to get" pdfthesis.log && \
	echo "Troisième compilation" && $(PDFLATEX) pdfthesis.tex

build/thesis.pdf: build/thesis.ps
	cd build ; \
	ps2pdf -dALLOWPSTRANSPARENCY thesis.ps

bespin: build/thesis.pdf fci-bh2016.pdf fci-els2017.pdf fci-lc2018.pdf
	rsync -avz $< ~/files/tmp/phd/
	rsync -avz $< bespin.org:files/tmp/phd/
	rsync -av fci-*.pdf ~/files/cs/
	rsync -av ~/files/cs/ tunes.org:files/cs/
	@echo ; echo "Visit at URL:" ; echo "    http://fare.tunes.org/tmp/phd/thesis.pdf" ; echo

build/thesis.html: $(ENGLISHTEX) common.hva
	cd build ; \
	hevea -nosymb -I ../../texstuff thesis.tex

build/toc.html: build/thesis.html
	cd build ; \
	hacha -o toc.html thesis.html

imagen: build/thesis.html
	cd build ; \
	$(IMAGEN) -res 400 -extra 'pnmscalefixed -reduce 2' thesis

smallimagen: build/thesis.html
	cd build ; \
	$(IMAGEN) -res 100 thesis

ASDF_SYSTEMS := /home/fare/.local/share/common-lisp/systems/
build/out.tex: $(wildcard *.lisp)
	# the Nix package for ps2epsi fails to find its utility file. Working around that
	[ -f build/ps2epsi ] || cp /nix/store/2pnnyyqmc6b5fxhgphlwc0nhdzbcj6xa-ghostscript-9.53.3/share/ghostscript/9.53.3/lib/ps2epsi.ps /nix/store/2pnnyyqmc6b5fxhgphlwc0nhdzbcj6xa-ghostscript-9.53.3/bin/ps2epsi build/
	PATH=$$PWD/build:$$PATH \
	$(CL) -sm fare-phd/build

figures: build/out.tex
	$(MAKE) all-figures

all-figures: build/out.tex
#	$(CL) -S "$$PWD:" -sm fare-phd/picture-conversion

thesis.x:	ps
	view.sh build/thesis.ps

thesis.v:	pdf
	evince --presentation --page-index $${p:-1} build/thesis.pdf

thesis.W:	html
	w3m $$PWD/build/thesis.html

thesis.K:	html
	konqueror $$PWD/build/thesis.html

build/test.dvi: test.tex build/out.tex
	cd build ; \
	$(LATEX) test.tex

build/test.ps: build/test.dvi
	cd build ; dvips `basename $<`

build/test.pdf: build/test.ps
	cd build ; \
	ps2pdf -dALLOWPSTRANSPARENCY test.ps

test.x:	tps
	view.sh build/test.ps

test.v:	build/test.pdf
	evince --presentation --page-index $${p:-1} build/test.pdf

WC:	html
	cd build ; \
	donuts.pl unhtml < thesis.html | wc

build.dir:
	mkdir -p build

fci16:
	slideshow --start $${p:-1} fci-bh2016.ss # --comment-on-slide

els17:
	slideshow --start $${p:-1} fci-els2017.ss # --comment-on-slide

fci17:
	slideshow --start $${p:-1} fci-ln2017.ss # --comment-on-slide

fci18:
	slideshow --start $${p:-1} fci-lc2018.ss # --comment-on-slide

ds18:
	slideshow --start $${p:-1} fci-ds2018.ss # --comment-on-slide

fci: ds18

%.pdf: %.ss
	slideshow --pdf -o $@ $<
