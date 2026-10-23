% Intro Options
\ProvidesClass{resume-openfont}[2014/04/30 CV class]
\NeedsTeXFormat{LaTeX2e}
\DeclareOption{print}{\def\@cv@print{}}
% compact: same look, tuned to hold a longer history on one page. Every length it changes is
% defined once below and used everywhere, so the two settings cannot drift apart.
\newif\if@cv@compact\@cv@compactfalse
\DeclareOption{compact}{\@cv@compacttrue}
\DeclareOption*{%
  \PassOptionsToClass{\CurrentOption}{article}
}
\ProcessOptions\relax
\LoadClass{article}

% Package Imports
\if@cv@compact
  \usepackage[hmargin=1.05cm, vmargin=0.6cm]{geometry}
\else
  \usepackage[hmargin=1.25cm, vmargin=0.75cm]{geometry}
\fi
\usepackage{hyperref}
\usepackage{fontspec}
\usepackage{xcolor}
\usepackage{titlesec}
\usepackage[absolute]{textpos}
\usepackage{enumitem}

% The lengths compact changes, in one place
\if@cv@compact
  \newcommand{\cv@namesize}{25pt}\newcommand{\cv@nameskip}{30pt}
  \newcommand{\cv@bodysize}{9.2pt}\newcommand{\cv@bodyskip}{11pt}
  \newcommand{\cv@rolegap}{7pt}\newcommand{\cv@sectiongap}{7pt}
  \newcommand{\cv@listgap}{1mm}\newcommand{\cv@itemgap}{0.6pt}
\else
  \newcommand{\cv@namesize}{32pt}\newcommand{\cv@nameskip}{40pt}
  \newcommand{\cv@bodysize}{10pt}\newcommand{\cv@bodyskip}{12pt}
  \newcommand{\cv@rolegap}{8pt}\newcommand{\cv@sectiongap}{10pt}
  \newcommand{\cv@listgap}{2mm}\newcommand{\cv@itemgap}{1pt}
\fi

% Color definitions
\definecolor{primary}{HTML}{2b2b2b}
\definecolor{headings}{HTML}{6A6A6A}
\definecolor{subheadings}{HTML}{333333}
\definecolor{date}{HTML}{666666}
\definecolor{links}{HTML}{333333}

% Set main fonts
\defaultfontfeatures{Mapping=tex-text}
\setmainfont[Color=primary]{Lato Light}

% Date command
\newcommand{\datestyle}[1]{
  \fontsize{9pt}{11pt}\fontspec{Lato Regular}\selectfont\color{date} #1
}

% Name command
\newcommand{\namesection}[3]{
  \centering{
    \fontsize{\cv@namesize}{\cv@nameskip}\fontspec{Lato Hairline}\selectfont #1
    \fontsize{\cv@namesize}{\cv@nameskip}\fontspec{Lato Light}\selectfont #2
  } \\[5pt]
  \centering{
    \fontsize{10pt}{12pt}\fontspec{Lato Regular}\selectfont #3
  }
  \noindent\makebox[\linewidth]{\color{headings}\rule{\paperwidth}{0.4pt}}
  \vspace{-15pt}
}

% Section seperators
\titlespacing{\section}{0pt}{0pt}{0pt}
\titlespacing{\subsection}{0pt}{0pt}{0pt}
\newcommand{\sectionsep}{\vspace{\cv@sectiongap}}

% Headings command
\titleformat{\section}{
  \vspace{10pt}
  \color{headings}\scshape\fontspec{Lato Light}\fontsize{14pt}{16pt}\selectfont \raggedright\uppercase
}{}{0em}{}

% Subsection command
\titleformat{\subsection}{
  \color{subheadings}\fontspec{Lato Regular}\fontsize{11pt}{11pt}\selectfont\bfseries\uppercase
}{}{0em}{}

% Role description (company | title | dates | location)
\newcommand{\runsubsection}[1]{
  \vspace{\cv@rolegap}
  \color{subheadings}\fontspec{Lato Bold}\fontsize{11pt}{11pt}\selectfont\bfseries #1 \normalfont
}

% Descriptors command
\newcommand{\descript}[1]{
  \color{subheadings}\raggedright\fontspec{Lato Regular}\fontsize{10pt}{12pt}\selectfont {#1} \normalfont
}

% Location command
\newcommand{\location}[1]{
  \color{headings}\raggedright\fontspec{Lato Regular}\fontsize{9pt}{11pt}\selectfont {#1} \normalfont
}

% Bullet Lists with fewer gaps command
\newenvironment{tightemize}{
  \vspace{\cv@listgap}
  \fontsize{\cv@bodysize}{\cv@bodyskip}\selectfont
  \begin{itemize}[leftmargin=*,itemsep=\cv@itemgap,topsep=0pt,parsep=0pt,partopsep=0pt]
  \setlength{\itemsep}{\cv@itemgap}
  \setlength{\parskip}{0pt}
  \setlength{\parsep}{0pt}
}{\end{itemize}\vspace{-\topsep}}

% Custom bold command
\newcommand{\custombold}[1]{
  \color{subheadings}\fontspec{Lato Regular}\selectfont\bfseries\MakeUppercase{#1}\normalfont
}
