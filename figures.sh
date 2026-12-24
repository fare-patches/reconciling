#!/usr/bin/env bash
# Extract each figure of build/out.tex as build/fig/NAME.pdf and NAME.svg.
# Usage: ./figures.sh [NAME...]  (default: all of them)
set -euo pipefail
cd "$(dirname "$0")/build"

# The macros named ar... only draw arrows for use in the text.
if [ $# -gt 0 ] ; then names=("$@") ; else
  mapfile -t names < <(sed -n 's/^\\newcommand{\\\([A-Za-z]*\)}.*/\1/p' out.tex |
    grep -v '^ar[A-Z]' | grep -vx testallfigures)
fi
for n in "${names[@]}" ; do
  grep -q "^\\\\newcommand{\\\\$n}" out.tex ||
    { echo "No figure named $n in build/out.tex" >&2 ; exit 1 ; }
done

# Typeset one figure per page, cropped to its contents.
{ echo '\documentclass[10pt]{book}'
  echo '\usepackage{common}'
  echo '\usepackage[active,tightpage]{preview}'
  echo '\setlength\PreviewBorder{4pt}'
  echo '\begin{document}'
  for n in "${names[@]}" ; do
    printf '\\begin{preview}\\%s\\end{preview}\n' "$n"
  done
  echo '\end{document}'
} > allfigures.tex
pdflatex -interaction=nonstopmode -halt-on-error allfigures.tex > /dev/null ||
  { grep -A5 '^!' allfigures.log >&2 ; exit 1 ; }

pages=$(pdfinfo allfigures.pdf | sed -n 's/^Pages: *//p')
[ "$pages" = "${#names[@]}" ] ||
  { echo "Expected ${#names[@]} pages, got $pages" >&2 ; exit 1 ; }

mkdir -p fig
i=0
for n in "${names[@]}" ; do
  i=$((i+1))
  # Unlike pdfseparate, this only keeps the fonts that the figure uses.
  pdftocairo -pdf -origpagesizes -f $i -l $i allfigures.pdf "fig/$n.pdf"
  pdftocairo -svg "fig/$n.pdf" "fig/$n.svg"
done
echo "$i figures in build/fig/"
