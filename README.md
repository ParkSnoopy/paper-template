# Paper Template

Reusable, unofficial XeLaTeX course-paper templates. Each template keeps neutral example content and editable metadata separate from reusable formatting, so you can drop in your own paper without touching layout code.

## Templates

| Template | Use case | Key features |
|----------|----------|--------------|
| [`templates/dlmuthesis`](templates/dlmuthesis/README.md) | Undergraduate humanities course paper (DLMU-derived) | Chinese abstract, TOC, bibliography, appendices, cover page |
| [`templates/zhuangzizhexue`](templates/zhuangzizhexue/README.md) | Philosophy course paper | Footnote-only citations, circled per-page footnotes, compact title block |

## Quick start

Pick a template, edit `main.tex` metadata, then build:

```sh
cd templates/<name>
latexmk main.tex
```

Output: `main.pdf` in the same directory.

### Source files outside the template directory

Keep `\documentclass{main}` (and the selected template's class options) even when the document lives elsewhere. Add the template directory to `TEXINPUTS` rather than putting a filesystem path in the class name. For example, in a POSIX shell from the repository root:

```sh
template_dir="$PWD/templates/zhuangzizhexue"
TEXINPUTS="$template_dir:${TEXINPUTS-}:" \
  latexmk -cd -r "$template_dir/latexmkrc" path/to/paper.tex
```

The absolute template path survives `latexmk -cd`. Preserve the trailing empty search-path entry so standard TeX packages remain discoverable; use your platform's path separator when adapting this command to other shells.

## Fonts

> [!WARNING]
> **Fonts are not bundled.** The following fonts must be installed on your system before compiling:
>
> - **Times New Roman** — for Latin text
> - **SimSun** (宋体) — for Chinese body text
> - **SimHei** (黑体) — for Chinese headings and bold
> - **KaiTi** (楷体) — for the author name on the cover
>
> These are proprietary system fonts (Microsoft / ZYEC). They are not redistributable, so they are excluded from this repository. The class loads them by font name; install them via your OS package manager or place them in your system's font directory.

## Documentation

- `CONTEXT.md` — design decisions, invariants, editing boundaries
- `CHANGELOG.md` — project history
- Each template has its own `README.md` with format details and citation rules
- [`tests/README.md`](tests/README.md) — compiled-PDF citation-link and layout regression checks

## License

GPL-3.0-or-later. See template READMEs for origin attributions.
