# Builds the METIS manual as manual.pdf with pdflatex.
#
#   make         builds manual.pdf
#   make clean   removes the files that a build generates, except manual.pdf
#                and manual.bbl
#
# Requires latexmk, pdflatex, and bibtex, all of which are part of TeX Live.
# The style files are in george-texmf, the references in manual.bib, and the
# figures in figures/*.pdf.

TEXINPUTS := .:./george-texmf:
export TEXINPUTS

SOURCES := manual.tex manual.bib \
           $(wildcard figures/*.pdf george-texmf/*.sty)

manual.pdf: $(SOURCES)
	latexmk -pdf -interaction=nonstopmode -halt-on-error manual.tex

clean:
	latexmk -c manual.tex

.PHONY: clean
