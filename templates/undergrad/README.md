# Paper Template (`undergrad`)

Self-contained, unofficial XeLaTeX template for an undergraduate thesis. Extracted from a supplied Word reference template; the source `.docx` artifact was removed after extraction. Follows the shared class/entry-point separation used across `templates/`.

## Files

- `main.tex`: user-facing thesis metadata, optional administrative form calls, and neutral example chapters.
- `main.cls`: reusable A4 layout, strict font checks, cover page, review form, abstracts, TOC, headings, captions, footnotes, bibliography, appendix, and declarations.
- `latexmkrc`: deterministic XeLaTeX build configuration.

No image assets are required by default.

## Customize

Edit metadata near the top of `main.tex`:

```tex
\university{XX大学}
\universitylogo{}
\cntitle{此处键入中文标题}
\entitle{English Thesis Title Placeholder}
\aauthor{姓名}
\stuid{学号}
\faculty{院系}
\major{专业}
\advisor{导师姓名}
\advisortitle{职称}
\paperdate{二〇二六}{五}
```

- Set `\universitylogo{path/to/logo.png}` to display an institutional banner image (scaled within `8.4 cm x 2.35 cm`); leave it empty to display the `\university` text heading instead.
- Leave `\entitle{}` empty to omit the English title row on the cover.
- Leave the second argument of `\paperdate{二〇二六}{}` empty to render `二〇二六年　月`.
- Set `\aiusedtrue`, `\aitool{...}`, and `\aiusage{...}` if you declare generative AI usage; `\aiusedfalse` (default) checks the unused option.

### Optional administrative forms

`main.tex` includes these forms by default. Delete the corresponding call in `main.tex` to opt out:

- `\makereviewform` — advisor review form (`导师评阅表`) immediately after the cover.
- `\makeoriginalitydeclaration` — originality and authorization declarations (`原创性声明` and `学位论文使用授权说明`, also added to the TOC).
- `\makeaideclaration` — generative AI usage declaration (`学位论文使用生成式人工智能工具声明`).

### Bibliography and citations

Use `\upcite{key}` (or `\upcite[12]{key}` with a page note) for superscript numeric citations, or `\cite{key}` for inline citations. Edit entries inside `\begin{thebibliography}{99} ... \end{thebibliography}` in `main.tex` following the Chinese (`《》`) and English (APA) examples.

## Fonts

The class enforces installed system fonts and halts with a class error if a required family is missing:

- **Times New Roman**
- **SimSun** (宋体)
- **SimHei** (黑体)
- **FangSong** (仿宋; falls back to `STFangsong`, then `FandolFang-Regular.otf`)

## Build

From this directory:

```sh
latexmk main.tex
```

Output file: `main.pdf`.

Clean intermediate files:

```sh
latexmk -c
```

## Extracted format and normalizations

- **Page geometry**: A4 (`210 mm x 297 mm`), `2.5 cm` top/bottom/left (`2.0 cm` margin + `0.5 cm` binding gutter), `2.0 cm` right, normalized `1.0 cm` header separation (from `0.98 cm`), `0.75 cm` footskip (`1.75 cm` footer from bottom edge). The advisor review form temporarily uses `3.0 cm` top, `2.5 cm` bottom, `2.6 cm` left/right.
- **Headers and footers**: Cover, review form, and backmatter declarations use `empty` style. Frontmatter (abstracts and TOC) uses centered uppercase Roman page numbers (`9 bp` Times New Roman) with no header. Body through acknowledgments applies centered thesis title (`9 bp` SimSun with `0.5 bp` rule) and centered `第X页` (`10.5 bp` SimHei) on every page, fixing the source `.docx`'s broken `titlePg` inheritance.
- **Body and abstracts**: `12 bp` (小四) SimSun + Times New Roman, `20 bp` baseline, `2em` first-line indent (normalizing the source Chinese abstract's `1.77ch` indent), justified. `摘要` and `ABSTRACT` headings use centered `16 bp` bold SimHei.
- **TOC**: Centered `18 bp` bold SimHei `目　录`; three levels at `11 bp` with dotted leaders and `0 / 11 bp / 22 bp` left indents.
- **Headings**: Chapter (`第X章`, centered `16 bp` SimHei, new page), Section (`2.1`, flush-left `16 bp` SimSun + TNR), Subsection (`2.1.1`, `2em` indent `14 bp` SimSun + TNR), Subsubsection (`2.1.1.1`, `2em` indent `12 bp` SimSun + TNR). Appendices number as `附录 A` and `附录A.1：`.
- **Captions, tables, footnotes**: Chapter-numbered captions (`图1.1` below figures, `表1.1` above tables) centered at `11 bp`; three-line tables at `10 bp`; circled footnotes (`①②③…`) at `9 bp` restarting each page.
