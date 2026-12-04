\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{mimosis}[2017/08/01 Minimal modern thesis class]

\PassOptionsToPackage{
	DIV  = 10,    % TODO: Make configurable
	BCOR = 0mm,   % Set to 0mm so typearea margins do not sum with geometry
}{typearea}

\PassOptionsToPackage{leqno}{amsmath}

\LoadClass[a4paper,
	twoside,
	11pt,
	leqno,
	cleardoublepage=empty,
	numbers=noenddot,
	titlepage,
	toc=bibliography,
	toc=index,]{scrbook}

% Page geometry (geometry loaded AFTER scrbook to prevent 0pt paper size errors and override typearea)
\RequirePackage{geometry}
\geometry{
	a4paper,
	twoside,
	inner=25mm,
	outer=25mm,
	top=35mm,
	bottom=35mm,
	bindingoffset=10mm,
	headheight=15pt,
}


%
\RequirePackage{iftex}
\newif\ifxetexorluatex\xetexorluatexfalse
\ifxetex
	\xetexorluatextrue
\fi
\ifluatex
	\xetexorluatextrue
\fi

\ifxetexorluatex
	\RequirePackage{fontspec}
\else
	\RequirePackage[T1]{fontenc}
	\RequirePackage[utf8]{inputenc}
\fi

% Makes it possible to switch between different languages in the text
% while keeping hyphenation rules correct. Should you add another one
% in the list, please ensure that `english` is the last one. The last
% language is used to control standard hyphenation.
\usepackage[italian]{babel}
\usepackage{hyphenat}

\RequirePackage[autostyle=true]{csquotes} % Context-sensitive quotation marks
\RequirePackage{makeidx}  % For creating indices
\RequirePackage{xspace}   % For automatically "eating" spaces

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Multi-line comments
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\newcommand{\comment}[1]{}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Fonts & colours
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\RequirePackage[dvipsnames]{xcolor}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Graphics
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\usepackage{tikz}
\RequirePackage{graphicx}
\graphicspath{%
	{Figures/}
		{./}
}

% Suppress warnings about page groups in PDFs. This is not justified
% in most of the cases. I am pretty sure I am including my images in
% the right manner.
\begingroup\expandafter\expandafter\expandafter\endgroup
\expandafter\ifx\csname pdfsuppresswarningpagegroup\endcsname\relax
\else
	\pdfsuppresswarningpagegroup=1\relax
\fi

\RequirePackage{subcaption}

% Make sub-references using \subref being typeset with parentheses.
% Otherwise, only the counter will be printed.
\captionsetup{subrefformat=parens}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Glossaries
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\RequirePackage[%
	acronym,
	nogroupskip,
	nopostdot,
	nonumberlist,
	toc,
]{glossaries}

% New style that prevents line-breaks between the full description and
% the acronym. Furthermore, it ensures that the acronym is always
% printed in an upright font.
\newacronymstyle{long-short-mimosis}
{%
	\GlsUseAcrEntryDispStyle{long-short}%
}%
{%
	\GlsUseAcrStyleDefs{long-short}%
	\renewcommand*{\genacrfullformat}[2]{%
		\glsentrylong{##1}##2~\textup{(\firstacronymfont{\glsentryshort{##1}})}%
	}%
	\renewcommand*{\Genacrfullformat}[2]{%
		\Glsentrylong{##1}##2~\textup{(\firstacronymfont{\glsentryshort{##1}})}%
	}%
	\renewcommand*{\genplacrfullformat}[2]{%
		\glsentrylongpl{##1}##2~\textup{(\firstacronymfont{\glsentryshortpl{##1}})}%
	}%
	\renewcommand*{\Genplacrfullformat}[2]{%
		\Glsentrylongpl{##1}##2~\textup{(\firstacronymfont{\Glsentryshortpl{##1}})}%
	}%
}

% A new glossary style that based on the long style of the glossaries
% package. It ensures that descriptions and entries are aligned.
\newglossarystyle{long-mimosis}{%
	\setglossarystyle{long}

	\renewcommand{\glossentry}[2]{%
		\glsentryitem{##1}\glstarget{##1}{\glossentryname{##1}} &
		\glossentrydesc{##1}\glspostdescription\space ##2\tabularnewline
	}%
}

% Constrain the description width to enforce breaks.
\setlength{\glsdescwidth}{10cm}

\setacronymstyle{long-short-mimosis}
\setglossarystyle{long-mimosis}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Paragraph lists & compact enumerations
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\RequirePackage{enumitem}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Spacing
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\RequirePackage{setspace}
\onehalfspacing

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Tables
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\RequirePackage{booktabs}
\RequirePackage{multirow}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Proper typesetting of units
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\RequirePackage{siunitx}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Mathematics
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\RequirePackage{amsmath}
\RequirePackage{amsthm}
\RequirePackage{amsfonts}
\RequirePackage{amssymb}
\RequirePackage{dsfont}
\RequirePackage{faktor}
\RequirePackage{mathtools}

\usepackage[normalem]{ulem} % Provides clean underlining
\usepackage{environ}        % Allows advanced environment control

% Fix the spacing of \left and \right. Use these with the proper bracket
% in order to ensure that they scale automatically.
\let\originalleft\left
\let\originalright\right
\renewcommand{\left}{\mathopen{}\mathclose\bgroup\originalleft}
\renewcommand{\right}{\aftergroup\egroup\originalright}

\usepackage{mathtools}

% Define a custom command for parentheses
\DeclarePairedDelimiter{\p}{(}{)}
% You can also do this for brackets and braces:
\DeclarePairedDelimiter{\br}{[}{]}
\DeclarePairedDelimiter{\set}{\{}{\}}

\DeclareMathOperator{\GLop}{GL}
\newcommand{\GL}[2]{\GLop_{#1}(#2)}

\DeclareMathOperator{\diag}{diag}
\DeclareMathOperator*\lowlim{\underline{lim}}
\DeclareMathOperator*\uplim{\overline{lim}}
\DeclareMathOperator*{\argmin}          {arg\,min}
\DeclareMathOperator {\dist}            {dist}
\DeclareMathOperator {\im}              {im}
% Kernel and Image operators (standard capitalized and left/right variants)
\DeclareMathOperator{\Ker}{Ker}
\let\Im\relax
\DeclareMathOperator{\Im}{Im}

% Left and Right Kernel / Image commands
\newcommand{\lKer}{\Ker_L}
\newcommand{\rKer}{\Ker_R}
\newcommand{\lIm}{\Im_L}
\newcommand{\rIm}{\Im_R}

% Lowercase variants if needed
\DeclareMathOperator{\kerop}{ker}
\newcommand{\lker}{\kerop_L}
\newcommand{\rker}{\kerop_R}

% Common operators used in the thesis
\newcommand{\rk}{\bm{R}}
\newcommand{\multirk}{\bm{R}_{\text{multilin}}}
\DeclareMathOperator{\rank}{rank}
\DeclareMathOperator{\Id}{Id}
\DeclareMathOperator{\nnz}{nnz}

\newcommand{\I}{{i\mkern1mu}}

% rank_k: use operatorname with subscript since \DeclareMathOperator
% does not accept math subscripts in the textual name.
\newcommand{\krk}[1]{\mathbf{k}_{#1}}
% brk (border rank) is typeset as an underlined rank operator
\newcommand{\brk}{\underline{\bm{R}}}
\DeclareMathOperator{\reshape}{RESHAPE}
% Vec operator
\makeatletter
\let\Vec\relax
\DeclareMathOperator{\Vec}{vec}
\let\vec\relax
\DeclareRobustCommand{\vec}{\Vec}
\makeatother

\newcommand{\domain}{\ensuremath{\mathds{D}}}
\newcommand{\real}  {\ensuremath{\mathds{R}}}

% Proper differential operators
\newcommand{\diff}[1]{\ensuremath{\operatorname{d}\!{#1}}}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Penalties
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\clubpenalty         = 10000
\widowpenalty        = 10000
\displaywidowpenalty = 10000

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Headers
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\RequirePackage{scrlayer-scrpage}
\pagestyle{scrheadings}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Typefaces for parts, chapters, and sections
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\renewcommand{\partformat}{\huge\partname~\thepart\autodot}
\renewcommand{\raggedpart}{\flushleft}

\setkomafont{part}{\normalfont\huge\scshape}

\setkomafont{sectioning}{\normalfont\scshape}
\setkomafont{descriptionlabel}{\normalfont\bfseries}

\setkomafont{caption}{\small}
\setkomafont{captionlabel}{\usekomafont{caption}}

% Large number for chapter
\renewcommand*{\chapterformat}{%
	\fontsize{50}{55}\selectfont\thechapter\autodot\enskip
}
