% Intro Options
\ProvidesClass{resume-openfont}[2014/04/30 CV class]
\NeedsTeXFormat{LaTeX2e}
\DeclareOption{print}{\def\@cv@print{}}
\DeclareOption*{%
  \PassOptionsToClass{\CurrentOption}{article}
}
\ProcessOptions\relax
\LoadClass{article}

% Package Imports
\usepackage[hmargin=1.25cm, vmargin=0.75cm]{geometry}
\usepackage{hyperref}
\usepackage{fontspec}
\usepackage{xcolor}
\usepackage{titlesec}
\usepackage[absolute]{textpos}
\usepackage{enumitem}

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
    \fontsize{32pt}{40pt}\fontspec{Lato Hairline}\selectfont #1
    \fontsize{32pt}{40pt}\fontspec{Lato Light}\selectfont #2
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
\newcommand{\sectionsep}{\vspace{10pt}}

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
  \vspace{8pt}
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
  \vspace{2mm}
  \begin{itemize}[leftmargin=*,itemsep=1pt,topsep=0pt,parsep=0pt,partopsep=0pt]
  \setlength{\itemsep}{1pt}
  \setlength{\parskip}{0pt}
  \setlength{\parsep}{0pt}
}{\end{itemize}\vspace{-\topsep}}

% Custom bold command
\newcommand{\custombold}[1]{
  \color{subheadings}\fontspec{Lato Regular}\selectfont\bfseries\MakeUppercase{#1}\normalfont
}
