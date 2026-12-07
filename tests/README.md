# PDF regression checks

These checks inspect rendered PDF output, not just LaTeX source.  
Requirements: `uvx`, Python 3.10+, XeLaTeX, `latexmk`, Poppler's `pdftohtml`, and the installed fonts listed in the root README.  
Run each block from its template directory in a POSIX shell.  
Artifacts are generated under `tests/output/`, which the test module resolves relative to its own file and Git ignores.  

## dlmuthesis

From `templates/dlmuthesis/`:  

```sh
test -f main.cls &&
latexmk -quiet -cd- -outdir=../../tests/output/dlmuthesis ../../tests/fixtures/citations.tex &&
pdftohtml -xml -hidden -fontfullname \
  ../../tests/output/dlmuthesis/citations.pdf ../../tests/output/dlmuthesis/citations.xml &&
uvx pytest ../../tests/test_pdf_outputs.py::CitationLinksTests tools/tests
```

## zhuangzizhexue

From `templates/zhuangzizhexue/`:  

```sh
test -f main.cls &&
latexmk -quiet -cd- -outdir=../../tests/output/zhuangzizhexue ../../tests/fixtures/metadata.tex &&
pdftohtml -xml -hidden -fontfullname \
  ../../tests/output/zhuangzizhexue/metadata.pdf ../../tests/output/zhuangzizhexue/metadata.xml &&
uvx pytest ../../tests/test_pdf_outputs.py::MetadataLayoutTests
```

## undergrad

From `templates/undergrad/`:  

```sh
test -f main.cls &&
latexmk -quiet -cd- -outdir=../../tests/output/undergrad ../../tests/fixtures/undergrad.tex &&
pdftohtml -xml -hidden -fontfullname \
  ../../tests/output/undergrad/undergrad.pdf ../../tests/output/undergrad/undergrad.xml &&
uvx pytest ../../tests/test_pdf_outputs.py::UndergradLayoutTests
```

## Coverage

The citation fixture puts references on distinct pages so incorrect targets cannot pass merely because all entries share a bibliography page. It exercises complete single- and double-digit superscript markers, repeated citations, optional page notes, appendix prefixes, unsorted pairs, compressed ranges, and ordinary inline citations. The checks preserve link ownership across XML element text and tails.

The metadata fixture exercises blank, affiliation-only, and student-ID-only title blocks. It measures first-line indentation after both numbered and unnumbered headings and checks that circled footnotes restart on every page. All fixture text and metadata are neutral examples.

The undergrad fixture checks neutral university placeholders, Roman frontmatter pagination, persistent body-page title headers and Arabic `第X页` footers, first-line indentation after chapter/section/subsection headings, per-page circled footnotes, chapter-numbered captions, appendix labels, and declaration pages.

Missing or malformed artifacts fail rather than silently skipping.  

Also build the populated template examples with `latexmk main.tex` from their respective directories. Before accepting layout changes, inspect the PDFs and build logs for clipping, missing glyphs, font substitution, unresolved citations, and font embedding.