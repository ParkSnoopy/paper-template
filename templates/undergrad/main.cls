% Unofficial undergraduate thesis class extracted from a reference Word template.
% Source .docx artifact was removed after extraction.
% !TeX program = xelatex
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{main}

\RequirePackage{iftex}
\ifXeTeX\else
  \ClassError{main}{XeLaTeX is required}{Compile with xelatex or latexmk.}
\fi

\LoadClass[UTF8,scheme=plain,fontset=none,zihao=-4,a4paper,oneside]{ctexrep}

\RequirePackage{fontspec}
\RequirePackage{geometry}
\RequirePackage{fancyhdr}
\RequirePackage{perpage}
\RequirePackage{xparse}
\RequirePackage{etoolbox}
\RequirePackage{graphicx}
\RequirePackage{array}
\RequirePackage{booktabs}
\RequirePackage{caption}
\RequirePackage{titletoc}
\RequirePackage{amssymb}
\RequirePackage{xurl}
\RequirePackage[hidelinks,unicode]{hyperref}

% A4 with 2.5 cm left (2.0 cm margin + 0.5 cm binding gutter) and 1.0 cm normalized header separation.
\geometry{
  top=2.5cm,
  bottom=2.5cm,
  left=2.5cm,
  right=2.0cm,
  headheight=14bp,
  headsep=1.0cm,
  footskip=0.75cm
}

% Supplied fonts are proprietary system fonts and are intentionally not bundled.
\newif\ifundergrad@tnrsingle
\IfFontExistsTF{Times New Roman}{
  \begingroup
    \font\undergrad@tnrreg="Times New Roman" at 10pt
    \font\undergrad@tnrital="Times New Roman/I" at 10pt
    \edef\undergrad@regname{\fontname\undergrad@tnrreg}%
    \edef\undergrad@italname{\fontname\undergrad@tnrital}%
    \ifx\undergrad@regname\undergrad@italname
      \aftergroup\undergrad@tnrsingletrue
    \fi
  \endgroup
  \ifundergrad@tnrsingle
    \setmainfont{Times New Roman}[AutoFakeBold=2,AutoFakeSlant=0.2]
  \else
    \setmainfont{Times New Roman}
  \fi
}{
  \ClassError{main}{Times New Roman is not installed}{Install Times New Roman before compiling.}
}
\IfFontExistsTF{SimSun}{
  \setCJKmainfont{SimSun}[AutoFakeBold=3,AutoFakeSlant=0.3]
  \setCJKmonofont{SimSun}
  \newCJKfontfamily\undergradsong{SimSun}[AutoFakeBold=3]
  \newfontfamily\undergradcircledfont{SimSun}
}{
  \ClassError{main}{SimSun is not installed}{Install SimSun before compiling.}
}
\IfFontExistsTF{SimHei}{
  \setCJKsansfont{SimHei}[AutoFakeBold=3]
  \newCJKfontfamily\undergradhei{SimHei}[AutoFakeBold=3]
}{
  \ClassError{main}{SimHei is not installed}{Install SimHei before compiling.}
}
\IfFontExistsTF{FangSong}{
  \newCJKfontfamily\undergradfangsong{FangSong}[AutoFakeBold=3]
}{
  \IfFontExistsTF{STFangsong}{
    \newCJKfontfamily\undergradfangsong{STFangsong}[AutoFakeBold=3]
  }{
    \IfFontExistsTF{FandolFang-Regular.otf}{
      \newCJKfontfamily\undergradfangsong{FandolFang-Regular.otf}[AutoFakeBold=3]
    }{
      \ClassError{main}{FangSong is not installed}{Install FangSong or TeX Live Fandol fonts before compiling.}
    }
  }
}

\setlength{\parindent}{2em}
\setlength{\parskip}{0bp}
\AtBeginDocument{\fontsize{12bp}{20bp}\selectfont}
\urlstyle{same}

% User-facing metadata.
\newcommand{\undergraduniversity}{XX大学}
\newcommand{\undergraduniversitylogo}{}
\newcommand{\undergradcntitle}{此处键入中文标题}
\newcommand{\undergradentitle}{English Thesis Title Placeholder}
\newcommand{\undergradauthor}{姓名}
\newcommand{\undergradstuid}{学号}
\newcommand{\undergradfaculty}{院系}
\newcommand{\undergradmajor}{专业}
\newcommand{\undergradadvisor}{导师姓名}
\newcommand{\undergradadvisortitle}{职称}
\newcommand{\undergradyear}{二〇二六}
\newcommand{\undergradmonth}{五}
\newif\ifundergrad@aiused
\undergrad@aiusedfalse
\newcommand{\undergradaitool}{}
\newcommand{\undergradaiusage}{}

\newcommand{\university}[1]{\renewcommand{\undergraduniversity}{#1}}
\newcommand{\universitylogo}[1]{\renewcommand{\undergraduniversitylogo}{#1}}
\newcommand{\cntitle}[1]{\renewcommand{\undergradcntitle}{#1}}
\newcommand{\entitle}[1]{\renewcommand{\undergradentitle}{#1}}
\newcommand{\aauthor}[1]{\renewcommand{\undergradauthor}{#1}}
\newcommand{\stuid}[1]{\renewcommand{\undergradstuid}{#1}}
\newcommand{\faculty}[1]{\renewcommand{\undergradfaculty}{#1}}
\newcommand{\major}[1]{\renewcommand{\undergradmajor}{#1}}
\newcommand{\advisor}[1]{\renewcommand{\undergradadvisor}{#1}}
\newcommand{\advisortitle}[1]{\renewcommand{\undergradadvisortitle}{#1}}
\newcommand{\paperdate}[2]{%
  \renewcommand{\undergradyear}{#1}%
  \renewcommand{\undergradmonth}{#2}%
}
\newcommand{\aiusedtrue}{\undergrad@aiusedtrue}
\newcommand{\aiusedfalse}{\undergrad@aiusedfalse}
\newcommand{\aitool}[1]{\renewcommand{\undergradaitool}{#1}}
\newcommand{\aiusage}[1]{\renewcommand{\undergradaiusage}{#1}}

% Frontmatter uses Roman footers without headers; mainmatter applies title header and page footer on every page.
\fancypagestyle{front}{%
  \fancyhf{}%
  \fancyfoot[C]{\rmfamily\fontsize{9bp}{12bp}\selectfont\thepage}%
  \renewcommand{\headrulewidth}{0bp}%
  \renewcommand{\footrulewidth}{0bp}%
}
\fancypagestyle{main}{%
  \fancyhf{}%
  \fancyhead[C]{\undergradsong\fontsize{9bp}{12bp}\selectfont\undergradcntitle}%
  \fancyfoot[C]{\undergradhei\fontsize{10.5bp}{14bp}\selectfont 第\thepage 页}%
  \renewcommand{\headrulewidth}{0.5bp}%
  \renewcommand{\footrulewidth}{0bp}%
}

\newcommand{\frontmatter}{%
  \clearpage
  \hypersetup{pageanchor=true}%
  \pagenumbering{Roman}%
  \pagestyle{front}%
  \let\ps@plain\ps@front
}
\newcommand{\mainmatter}{%
  \clearpage
  \hypersetup{pageanchor=true}%
  \pagenumbering{arabic}%
  \setcounter{page}{1}%
  \pagestyle{main}%
  \let\ps@plain\ps@main
}

% Headings and chapter-numbered captions.
\renewcommand{\thechapter}{\chinese{chapter}}
\renewcommand{\thesection}{\arabic{chapter}.\arabic{section}}
\renewcommand{\thesubsection}{\thesection.\arabic{subsection}}
\renewcommand{\thesubsubsection}{\thesubsection.\arabic{subsubsection}}
\renewcommand{\thefigure}{\arabic{chapter}.\arabic{figure}}
\renewcommand{\thetable}{\arabic{chapter}.\arabic{table}}

\ctexset{
  contentsname = {{\fontsize{18bp}{24bp}\bfseries\selectfont 目\quad 录}},
  bibname = {参考文献},
  figurename = {图},
  tablename = {表},
  chapter = {
    format = \centering\undergradhei\fontsize{16bp}{20bp}\selectfont,
    nameformat = {},
    titleformat = {},
    name = {第,章},
    number = \chinese{chapter},
    aftername = {\hspace{0.5em}},
    beforeskip = 12bp,
    afterskip = 16bp,
    afterindent = true,
    fixskip = true
  },
  section = {
    format = \undergradsong\fontsize{16bp}{20bp}\selectfont,
    name = {,},
    number = \thesection,
    aftername = {\hspace{0.5em}},
    indent = 0bp,
    beforeskip = 12bp,
    afterskip = 10bp,
    afterindent = true,
    fixskip = true
  },
  subsection = {
    format = \undergradsong\fontsize{14bp}{20bp}\selectfont,
    name = {,},
    number = \thesubsection,
    aftername = {\hspace{0.5em}},
    indent = 2em,
    beforeskip = 10bp,
    afterskip = 8bp,
    afterindent = true,
    fixskip = true
  },
  subsubsection = {
    format = \undergradsong\fontsize{12bp}{20bp}\selectfont,
    name = {,},
    number = \thesubsubsection,
    aftername = {\hspace{0.5em}},
    indent = 2em,
    beforeskip = 8bp,
    afterskip = 6bp,
    afterindent = true,
    fixskip = true
  },
  appendix = {
    name = {附录~},
    number = \Alph{chapter}
  }
}
\setcounter{secnumdepth}{3}
\setcounter{tocdepth}{2}

\AddToHook{cmd/appendix/after}{%
  \renewcommand{\thechapter}{\Alph{chapter}}%
  \renewcommand{\thesection}{\Alph{chapter}.\arabic{section}}%
  \renewcommand{\thefigure}{\Alph{chapter}.\arabic{figure}}%
  \renewcommand{\thetable}{\Alph{chapter}.\arabic{table}}%
  \ctexset{
    section = {
      format = \undergradsong\fontsize{12bp}{20bp}\selectfont,
      name = {附录,：},
      number = \thesection,
      aftername = {},
      indent = 2em
    }
  }%
}

% TOC levels 1-3 at 11 bp with dotted leaders.
\contentsmargin{0pt}
\titlecontents{chapter}
  [0bp]
  {\fontsize{11bp}{15bp}\selectfont\addvspace{5bp}}
  {\thecontentslabel\hspace{0.5em}}
  {}
  {\titlerule*[4bp]{.}\thecontentspage}
\titlecontents{section}
  [11bp]
  {\fontsize{11bp}{15bp}\selectfont\addvspace{5bp}}
  {\thecontentslabel\hspace{0.5em}}
  {}
  {\titlerule*[4bp]{.}\thecontentspage}
\titlecontents{subsection}
  [22bp]
  {\fontsize{11bp}{15bp}\selectfont\addvspace{5bp}}
  {\thecontentslabel\hspace{0.5em}}
  {}
  {\titlerule*[4bp]{.}\thecontentspage}

% Captions and table float body size.
\DeclareCaptionFont{undergradcap}{\undergradsong\fontsize{11bp}{15bp}\selectfont}
\captionsetup{
  font=undergradcap,
  labelsep=space,
  justification=centering
}
\captionsetup[figure]{position=bottom,aboveskip=6bp,belowskip=6bp}
\captionsetup[table]{position=top,aboveskip=12bp,belowskip=6bp}
\AtBeginEnvironment{table}{\fontsize{10bp}{14bp}\selectfont}

% Circled footnote numbers restart on each page; treat circled glyphs as CJK so body prose matches SimSun.
\xeCJKDeclareCharClass{CJK}{"2460 -> "2473}
\counterwithout{footnote}{chapter}
\MakePerPage{footnote}
\newcommand{\undergradcircled}[1]{%
  \ifcase#1\or ①\or ②\or ③\or ④\or ⑤\or ⑥\or ⑦\or ⑧\or ⑨\or ⑩%
  \or ⑪\or ⑫\or ⑬\or ⑭\or ⑮\or ⑯\or ⑰\or ⑱\or ⑲\or ⑳%
  \else\textcircled{\scriptsize#1}\fi}
\renewcommand{\thefootnote}{\undergradcircled{\value{footnote}}}
\renewcommand{\@makefnmark}{%
  \hbox{\textsuperscript{\normalfont\undergradcircledfont\@thefnmark}}}
\renewcommand{\footnoterule}{%
  \kern-3bp
  \hrule width .25\textwidth height .5bp
  \kern2.86bp
}
\setlength{\skip\footins}{12bp plus 2bp minus 2bp}
\setlength{\footnotesep}{10.8bp}
\renewcommand{\footnotesize}{\fontsize{9bp}{11bp}\selectfont}

% Cover page.
\newcommand{\undergrad@coverrow}[2]{%
  {\undergradhei\fontsize{15bp}{20bp}\selectfont\makebox[4em][l]{#1}：} &
  \rule{0pt}{1.0cm}{\undergradfangsong\fontsize{16bp}{20bp}\selectfont #2} \\ \cline{2-2}%
}
\newcommand{\makepages}{%
  \clearpage
  \hypersetup{pageanchor=false}%
  \thispagestyle{empty}%
  \begin{center}
    \vspace*{0.4cm}
    \ifdefempty{\undergraduniversitylogo}{%
      \ifdefempty{\undergraduniversity}{\vspace*{1.6cm}}{%
        {\undergradhei\bfseries\fontsize{22bp}{28bp}\selectfont\undergraduniversity\par}%
        \vspace{0.8cm}%
      }%
    }{%
      \includegraphics[width=8.4cm,height=2.35cm,keepaspectratio]{\undergraduniversitylogo}\par
      \vspace{0.6cm}%
    }%
    {\undergradhei\fontsize{36bp}{42bp}\selectfont 本科生毕业论文\par}
    \vspace{1.2cm}
    {\setlength{\arrayrulewidth}{0.75pt}%
    \begin{tabular}{@{}>{\centering\arraybackslash}p{2.8cm}>{\centering\arraybackslash}p{10.2cm}@{}}
      \rule{0pt}{1.3cm}{\undergradsong\fontsize{22bp}{26bp}\selectfont 题目：} &
      {\undergradhei\fontsize{26bp}{32bp}\selectfont\undergradcntitle} \\ \cline{2-2}
      \ifdefempty{\undergradentitle}{}{%
        \rule{0pt}{1.3cm} &
        {\undergradhei\fontsize{26bp}{32bp}\selectfont\undergradentitle} \\ \cline{2-2}%
      }%
    \end{tabular}\par}
    \vfill
    {\setlength{\arrayrulewidth}{0.75pt}%
    \begin{tabular}{@{}>{\raggedleft\arraybackslash}p{3.2cm}>{\centering\arraybackslash}p{7.6cm}@{}}
      \undergrad@coverrow{姓\hfill 名}{\undergradauthor}
      \undergrad@coverrow{学\hfill 号}{\undergradstuid}
      \undergrad@coverrow{院\hfill 系}{\undergradfaculty}
      \undergrad@coverrow{专\hfill 业}{\undergradmajor}
      \undergrad@coverrow{导师姓名}{\undergradadvisor}
    \end{tabular}\par}
    \vfill
    {\undergradhei\fontsize{16bp}{22bp}\selectfont
      \undergradyear 年\ifdefempty{\undergradmonth}{\quad}{\undergradmonth} 月\par}
    \vspace*{0.4cm}
  \end{center}
  \clearpage
  \hypersetup{pageanchor=true}%
}

% Optional advisor review form (delete \makereviewform in main.tex to opt out).
\newcommand{\makereviewform}{%
  \clearpage
  \hypersetup{pageanchor=false}%
  \newgeometry{top=3.0cm,bottom=2.5cm,left=2.6cm,right=2.6cm}%
  \thispagestyle{empty}%
  {\centering\undergradsong\bfseries\fontsize{16bp}{22bp}\selectfont
    \ifdefempty{\undergraduniversity}{}{\undergraduniversity}%
    本科毕业论文导师评阅表\par}%
  \vspace{0.4cm}%
  {\undergradsong\fontsize{12bp}{18bp}\selectfont
  \setlength{\arrayrulewidth}{0.5pt}%
  \renewcommand{\arraystretch}{1.45}%
  \noindent\begin{tabular}{|>{\centering\arraybackslash}m{\dimexpr3.95cm-2\tabcolsep\relax}|>{\centering\arraybackslash}m{\dimexpr3.75cm-2\tabcolsep\relax}|>{\centering\arraybackslash}m{\dimexpr2.5cm-2\tabcolsep\relax}|>{\centering\arraybackslash}m{\dimexpr5.5cm-2\tabcolsep\relax}|}
    \hline
    学生姓名 & \undergradauthor & 学号 & \undergradstuid \\
    \hline
    院系 & \undergradfaculty & 专业 & \undergradmajor \\
    \hline
    指导教师 & \undergradadvisor & 职称 & \undergradadvisortitle \\
    \hline
    \multicolumn{1}{|>{\raggedright\arraybackslash}m{\dimexpr3.95cm-2\tabcolsep\relax}|}{毕业论文题目} &
    \multicolumn{3}{>{\centering\arraybackslash}m{\dimexpr11.75cm-2\tabcolsep\relax}|}{\undergradcntitle} \\
    \hline
    \multicolumn{1}{|>{\raggedright\arraybackslash}m{\dimexpr3.95cm-2\tabcolsep\relax}|}{导师是否同意参加毕业论文答辩} &
     &
    建议成绩（可选填） &
     \\
    \hline
    \begin{minipage}[c][14.5cm][c]{\dimexpr3.95cm-2\tabcolsep\relax}
      \centering 导师评语
    \end{minipage} &
    \multicolumn{3}{l|}{%
      \begin{minipage}[c][14.5cm][s]{\dimexpr11.75cm-2\tabcolsep\relax}
        \vspace{4bp}%
        \noindent（包括但不限于对论文选题意义、行文逻辑、专业素养、学术规范以及是否符合培养方案目标等方面评价）\par
        \vfill
        \hfill 导师签名：\hspace{4.5em}\underline{\hspace{2.5em}}年\underline{\hspace{1.8em}}月\underline{\hspace{1.8em}}日
        \vspace{4bp}%
      \end{minipage}%
    } \\
    \hline
  \end{tabular}\par}%
  \clearpage
  \restoregeometry
  \hypersetup{pageanchor=true}%
}

% Chinese and English abstract environments.
\newenvironment{cnabstract}[1]{%
  \clearpage
  \def\undergrad@cnkw{#1}%
  \begin{center}
    {\undergradhei\bfseries\fontsize{16bp}{20bp}\selectfont 摘要\par}
  \end{center}
  \vspace{8bp}%
  \fontsize{12bp}{20bp}\selectfont
  \setlength{\parindent}{2em}%
}{%
  \par\vspace{12bp}%
  {\noindent\hspace*{2em}关键词：\undergrad@cnkw\par}%
}

\newenvironment{enabstract}[1]{%
  \clearpage
  \def\undergrad@enkw{#1}%
  \begin{center}
    {\undergradhei\bfseries\fontsize{16bp}{20bp}\selectfont ABSTRACT\par}
  \end{center}
  \vspace{8bp}%
  \rmfamily\fontsize{12bp}{20bp}\selectfont
  \setlength{\parindent}{0bp}%
}{%
  \par\vspace{12bp}%
  {\noindent KEY WORDS: \undergrad@enkw\par}%
}

% Bibliography and acknowledgments.
\renewenvironment{thebibliography}[1]{%
  \clearpage
  \phantomsection
  \chapter*{\bibname}%
  \addcontentsline{toc}{chapter}{\bibname}%
  \fontsize{12bp}{20bp}\selectfont
  \list{\@biblabel{\@arabic\c@enumiv}}{%
    \settowidth\labelwidth{\@biblabel{#1}}%
    \setlength{\labelsep}{0.5em}%
    \setlength{\leftmargin}{\dimexpr\labelwidth+\labelsep\relax}%
    \setlength{\itemsep}{2bp}%
    \setlength{\parsep}{0bp}%
    \@openbib@code
    \usecounter{enumiv}%
    \let\p@enumiv\@empty
    \renewcommand\theenumiv{\@arabic\c@enumiv}%
  }%
  \sloppy
  \clubpenalty4000
  \widowpenalty4000
  \sfcode`\.\@m
}{%
  \def\@noitemerr{\@latex@warning{Empty `thebibliography' environment}}%
  \endlist
}

\NewDocumentCommand{\upcite}{o m}{%
  \nobreak\textsuperscript{\IfNoValueTF{#1}{\cite{#2}}{\cite[#1]{#2}}}%
}

\newenvironment{acknowledgments}{%
  \clearpage
  \phantomsection
  \chapter*{致谢}%
  \addcontentsline{toc}{chapter}{致谢}%
  \fontsize{12bp}{20bp}\selectfont
}{\par}

% Optional declarations (delete calls in main.tex to opt out).
\newcommand{\undergrad@schoolname}{%
  \if\relax\detokenize\expandafter{\undergraduniversity}\relax 学校\else\undergraduniversity\fi
}
\newcommand{\makeoriginalitydeclaration}{%
  \clearpage
  \pagestyle{empty}%
  \phantomsection
  \chapter*{\undergrad@schoolname 学位论文原创性声明和使用授权说明}%
  \thispagestyle{empty}%
  \addcontentsline{toc}{chapter}{\undergrad@schoolname 学位论文原创性声明和使用授权说明}%
  {\undergradsong\fontsize{12bp}{18bp}\selectfont
    {\centering\bfseries\fontsize{14bp}{20bp}\selectfont 原创性声明\par}
    \vspace{6bp}
    \setlength{\parindent}{2em}%
    本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品或成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本声明的法律结果由本人承担。\par
    \vspace{24bp}
    \begin{flushright}
      论文作者签名：\hspace*{6em}\\[6bp]
      日期：\hspace{1.5em}年\hspace{1.5em}月\hspace{1.5em}日\hspace*{1em}
    \end{flushright}
    \vspace{28bp}
    {\centering\bfseries\fontsize{14bp}{20bp}\selectfont 学位论文使用授权说明\par}
    \vspace{6bp}
    本人完全了解\undergrad@schoolname 关于收集、保存、使用学位论文的规定，即：\par
    \begin{list}{\textbullet}{%
      \setlength{\leftmargin}{2.5em}%
      \setlength{\labelwidth}{1em}%
      \setlength{\labelsep}{0.5em}%
      \setlength{\itemsep}{2bp}%
      \setlength{\parsep}{0bp}%
      \setlength{\topsep}{4bp}%
    }
      \item 按照学校要求提交学位论文的印刷本和电子版本；
      \item 学校有权保存学位论文的印刷本和电子版，并提供目录检索与阅览服务，在校园网上提供服务；
      \item 学校可以采用影印、缩印、数字化或其它复制手段保存论文；
    \end{list}
    \vspace{28bp}
    \begin{flushright}
      论文作者签名：\hspace*{4em}导师签名：\hspace*{4em}\\[8bp]
      日期：\hspace{1.5em}年\hspace{1.5em}月\hspace{1.5em}日\hspace*{4em}
    \end{flushright}
  }%
}

\newcommand{\undergrad@checkbox}[1]{%
  \makebox[1.2em][c]{\ifnum#1=1 \rlap{$\square$}$\checkmark$\else$\square$\fi}%
}
\newcommand{\makeaideclaration}{%
  \clearpage
  \pagestyle{empty}%
  {\undergradsong\fontsize{12bp}{18bp}\selectfont
    {\centering\bfseries\fontsize{14bp}{20bp}\selectfont 学位论文使用生成式人工智能工具声明\par}
    \vspace{12bp}
    \setlength{\parindent}{2em}%
    本人郑重声明，本人所提交的学位论文《\underline{\undergradcntitle}》，严格遵守学术道德、学术诚信及《中华人民共和国学位法》和\undergrad@schoolname 的有关规定。在论文撰写过程中，对生成式人工智能工具的使用情况如实声明如下：\par
    \vspace{6bp}
    \noindent\hspace*{2em}\undergrad@checkbox{\ifundergrad@aiused 1\else 0\fi}\ 本人科学、合理、透明地使用了生成式人工智能（AIGC）工具\ifdefempty{\undergradaitool}{\underline{\hspace{3em}}}{\underline{\undergradaitool}}，主要用于\ifdefempty{\undergradaiusage}{\underline{\hspace{4em}}}{\underline{\undergradaiusage}}等非核心研究工作。论文的核心观点、实验设计、数据分析及结论均由本人在导师指导下独立完成，不存在AI代写、剽窃、伪造数据等学术不端行为。本人对使用该工具生成的内容进行了审查和编辑，并对本论文内容承担全部责任。\par
    \vspace{6bp}
    \noindent\hspace*{2em}\undergrad@checkbox{\ifundergrad@aiused 0\else 1\fi}\ 本人在撰写过程中未使用生成式人工智能工具。\par
    \vspace{6bp}
    本人承诺上述声明及明细内容完全属实。如有因隐瞒、虚报生成式人工智能工具使用情况而导致的学术不端行为，本人愿意承担由此引起的一切学术诚信责任。\par
    \vspace{24bp}
    \noindent\hspace*{2em}论文作者签名：\underline{\hspace{8em}}\par
    \vspace{6bp}
    \noindent\hspace*{2em}日期：\underline{\hspace{2em}}年\underline{\hspace{1.5em}}月\underline{\hspace{1.5em}}日\par
  }%
}

\AtBeginDocument{%
  \hypersetup{
    pdftitle={\undergradcntitle},
    pdfauthor={\undergradauthor}
  }%
}
