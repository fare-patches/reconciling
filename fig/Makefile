
all:	x

.PHONY:	x

ifeq ".depend" "$(wildcard .depend)"
include .depend
else
ERROR! Missing file Rules.make -- cannot proceed !!!
endif

LATEX = latex
PDFLATEX = pdflatex # --shell-escape

localveryclean:
	-@$(RM) $(wildcard \
		*.tex *.pdf *.png *.ps *.eps *.epdf *.log .depend)

