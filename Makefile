# $Id: Makefile,v 1.52 2005/03/03 01:13:11 fare Exp $

all:	x
fig:	tx
html:	thesis.html toc.html imagen
dvi:	thesis.dvi
xdvi:	thesis.xdvi
ps:	thesis.ps
pdf:	thesis.pdf
pdf2:	pdfthesis.pdf
x:	thesis.x
v:	thesis.v
a:	thesis.acro
W:	thesis.W
K:	thesis.K
tps:	test.ps
tx:	test.x

.PHONY:		html dvi ps pdf pdf2 x v a xdvi W K WC tps tx fig \
	thesis.x thesis.acro thesis.W thesis.K \
	links imagen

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
IMAGEN = ./imagen
else
IMAGEN = imagen
endif

localveryclean:
	-@$(RM) $(wildcard \
		*.pdf *.ps *.html \
		fig/*.eps fig/*.pdf fig/*.gif fig/*.bak \
		.Z*)

links:
	-for i in $(TEXLINKS) ; do ln -s ../texstuff/$$i ./ ; done
	ln -s /usr/lib/plt/collects/slatex/slatex.sty .
#	-ln -s pdftricks/pdftricks.sty .

COMMONTEX = farepst.sty faretex.sty fare.bib \
	contents.tex bibliography.tex abstract.tex resume.tex \
	out.tex
FRENCHTEX = fr/these.tex fr/these.sty fr/these.tex fr/fr.tex \
	fr/couverture.tex \
	fr/introduction.tex fr/conclusion.tex \
	fr/semantique.tex fr/architecture.tex \
	fr/amorcage.tex fr/repartition.tex \
	fr/appendicea.tex \
	$(COMMONTEX)
ENGLISHTEX = thesis.tex \
	front.tex introduction.tex conclusion.tex \
	semantics.tex architecture.tex \
	formalisms.tex bootstrap.tex distribution.tex languages.tex \
	$(COMMONTEX)

thesis.dvi: $(ENGLISHTEX) common.sty
	echo "Première compilation ($*)"
	./slatex-pp $*.tex
	$(LATEX) $*.tex
	-grep -q "Warning: Citation" $*.log && \
	echo "Making $*.bbl" && $(MAKE) $*.bbl
	-grep -q "Rerun to get" $*.log && \
	echo "Deuxième compilation" && $(LATEX) $*.tex
	-grep -q "Rerun to get" $*.log && \
	echo "Troisième compilation" && $(LATEX) $*.tex

pdfthesis.pdf: $(ENGLISHTEX) common.sty
	ln -sf thesis.tex pdfthesis.tex
	echo "Première compilation ($*)"
	./slatex-pp $*.tex
	$(PDFLATEX) $*.tex
	-grep -q "Warning: Citation" $*.log && \
	echo "Making $*.bbl" && $(MAKE) $*.bbl
	-grep -q "Warning: Citation" $*.log && \
	grep -q "Rerun to get" $*.log && \
	echo "Deuxième compilation" && $(PDFLATEX) $*.tex
	-grep -q "Rerun to get" $*.log && \
	echo "Troisième compilation" && $(PDFLATEX) $*.tex

thesis.pdf: thesis.ps
	ps2pdf $<

thesis.html: $(ENGLISHTEX) common.hva
	hevea -nosymb -I ../texstuff $*.tex

toc.html: thesis.html
	hacha -o toc.html $<

imagen: thesis.html
	$(IMAGEN) -res 400 -extra 'pnmscalefixed -reduce 2' thesis

smallimagen: thesis.html
	$(IMAGEN) -res 100 thesis

out.tex: figures.lisp
	clisp -q -x '(load "$<")'

thesis.x:	ps
	view.sh thesis.ps &

thesis.v:	pdf
	view.sh thesis.pdf &

thesis.acro:	pdf
	acroread thesis.pdf &

thesis.W:	html
	w3m thesis.html

thesis.K:	html
	konqueror thesis.html

test.dvi: test.tex out.tex
	$(LATEX) $*.tex

test.x:	tps
	view.sh test.ps &

WC:	html
	donuts.pl unhtml < thesis.html | wc

