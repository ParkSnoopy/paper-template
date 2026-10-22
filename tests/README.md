# PDF regression checks

These checks inspect rendered PDF output, not just LaTeX source. Requirements: Python 3.10+, XeLaTeX, `latexmk`, Poppler's `pdftohtml`, and the installed fonts listed in the root README. Python uses only the standard library.

From the repository root in a POSIX shell, run the block together so the output directory remains available to the checks. The subshell stops at the first failed build or test without changing your shell's error-handling options:

```sh
(
  set -e
  PKU_TEMPLATE_CHECK_DIR="$(mktemp -d)"
  export PKU_TEMPLATE_CHECK_DIR

  for template in dlmuthesis zhuangzizhexue; do
    case "$template" in
      dlmuthesis) fixture=citations ;;
      zhuangzizhexue) fixture=metadata ;;
    esac
    template_dir="$PWD/templates/$template"
    TEXINPUTS="$template_dir:${TEXINPUTS-}:" \
      latexmk -quiet -cd -r "$template_dir/latexmkrc" \
        -outdir="$PKU_TEMPLATE_CHECK_DIR/$fixture" "tests/fixtures/$fixture.tex"
    pdftohtml -xml -hidden -fontfullname \
      "$PKU_TEMPLATE_CHECK_DIR/$fixture/$fixture.pdf" \
      "$PKU_TEMPLATE_CHECK_DIR/$fixture/$fixture.xml"
  done

  python3 -B -m unittest discover -s tests
  python3 -B -m unittest discover -s templates/dlmuthesis/tools/tests
)
```

The citation fixture puts references on distinct pages so incorrect targets cannot pass merely because all entries share a bibliography page. It exercises complete single- and double-digit superscript markers, repeated citations, optional page notes, appendix prefixes, unsorted pairs, compressed ranges, and ordinary inline citations. The checks preserve link ownership across XML element text and tails.

The metadata fixture exercises blank, affiliation-only, and student-ID-only title blocks. It measures first-line indentation after both numbered and unnumbered headings and checks that circled footnotes restart on every page. All fixture text and metadata are neutral examples.

Without `PKU_TEMPLATE_CHECK_DIR`, the PDF tests explicitly skip. With it set, missing or malformed artifacts fail rather than silently skipping. Generated artifacts remain in the selected temporary directory, outside source control.

Also build both templates' populated examples with `latexmk main.tex` from their respective directories. Before accepting layout changes, inspect the PDFs and build logs for clipping, missing glyphs, font substitution, unresolved citations, and font embedding.