%%
%% This is file `xourse.cls',
%% generated with the docstrip utility.
%%
%% The original source files were:
%%
%% ximera.dtx  (with options: `classXourse')
%% src/features.dtx  (with options: `classXourse')
%% src/classoptions.dtx  (with options: `classXourse')
%% src/activity.dtx  (with options: `classXourse')
%% src/sectioning.dtx  (with options: `classXourse')
%% src/logo.dtx  (with options: `classXourse')
%% src/graded.dtx  (with options: `classXourse')
%% ------------:| ------------------------------------------------------------
%%       ximera:| Simultaneously writing print and online interactive materials
%%       Author:| Jim Fowler and Oscar Levin and Jason Nowell and Wim Obbels and Hans Parshall and Bart Snapp
%%       E-mail:| bart.snapp@gmail.com
%%      License:| Released under the LaTeX Project Public License v1.3c or later
%%          See:| http://www.latex-project.org/lppl.txt
%% 
\NeedsTeXFormat{LaTeX2e}[1999/12/01]
\ProvidesClass{xourse}
 [2024/05/12 v1.5.1
 Combining Ximera activities into Xourses]


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%%
%%%%%%%% The following is from features.dtx
%%
\newif\ifxmShowXourseTOC% Automatically print the collection table of contents.
\xmShowXourseTOCtrue% Default: include ToC.
\newif\ifxmBreakAfterActivity% Start a new PDF page after an included activity.
\xmBreakAfterActivitytrue% Default: break pages.


%%
%%%%%%%% The following is from classoptions.dtx
%%
\DeclareOption{notoc}{\xmShowXourseTOCfalse}
\DeclareOption{nonewpage}{\xmBreakAfterActivityfalse}
% Remaining shared options are forwarded to ximera below.
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{ximera}}
\ProcessOptions\relax
\LoadClass{ximera}
%%
%%%%%%%% The following is from activity.dtx
%%
%% Inclusion is already grouped. Inherit the live collection author and
%% make any explicit activity author assignment local to that group.
\newcommand{\xm@setIncludedAuthor}[1]{\def\@author{#1}}
\newcommand{\skip@preamble}{%
    \let\author\xm@setIncludedAuthor%
    \let\document\relax\let\enddocument\relax%
    \newenvironment{document}{\let\input\otherinput}{}%
    \renewcommand{\documentclass}[2][subfiles]{}}
\let\otherinput\input
\let\othermaketitle\maketitle
%% The cover renderer owns only visible title-page content. The processor
%% retains page style, page transitions, ToC policy and the one-shot legacy
%% restoration of the captured activity title command.
\def\xm@processBookTitle{ %
\pagestyle{empty}
\xmBookTitleFormat{\@title}{\xmRenderAuthorText{\@author}}{\@date}%
\clearpage
\ifxmShowXourseTOC
  \tableofcontents\clearpage
  \clearpage
\fi
\pagestyle{main}
\let\maketitle\othermaketitle
}
\renewcommand{\maketitle}{\xm@processBookTitle}
\relax

%% Select the renderer locally instead of tracking a parallel practice Boolean.
\let\xm@ordinaryRoleTitle\xm@renderRoleTitle
\def\xm@practiceRoleTitle#1#2#3#4{\xmPracticeTitleFormat{#1}{#2}{#3}{#4}}
%% Shared inclusion processor. Keep key application and input restoration
%% at their historical caller boundaries (including pagination).
\def\xm@inputActivityFile#1#2{%
  \renewcommand{\input}[1]{}%
  \begingroup
    #1\skip@preamble
    % Abstracts belong to the included file, not to the collection or
    % a preceding activity. Restore the surrounding value after the input.
    \let\xm@savedAbstract\theabstract
    \global\let\theabstract\@empty
    \otherinput{#2}%
    \global\let\theabstract\xm@savedAbstract
  \endgroup
}
\def\xm@finishActivityInclusion{%
  \ifxmBreakAfterActivity\clearpage\else\xmBetweenActivities\fi
}
\newcommand{\activity}[2][]{%
  \setkeys{activity}{#1}
  \xm@inputActivityFile{\let\xm@renderRoleTitle\xm@ordinaryRoleTitle}{#2}%
  \xm@finishActivityInclusion
  \let\input\otherinput}
\relax

\newcommand{\practice}[2][]{\ifxmShowPracticePaths\xmPracticePathFormat{#2}\else\space\fi%
  \setkeys{practice}{#1}%!!!!!
  \xm@inputActivityFile{\let\xm@renderRoleTitle\xm@practiceRoleTitle}{#2}%
  \let\input\otherinput}
\relax

\renewcommand*\l@section{\@dottedtocline{1}{1.5em}{4.2em}}
\renewcommand*\l@subsection{\@dottedtocline{2}{3.8em}{4.2em}}
\newcommand*{\logo}[1]{%
  \ifx\@onlypreamble\@notprerr
    \ClassError{xourse}{logo can only be used in the preamble}
      {Move your logo command to the preamble}
  \else %
    \IfFileExists{#1}%
      {\gdef\xourse@logo{#1}}%
      {\ClassError{xourse}{logo file does not exist}
        {To use logo, make sure that the referenced image file exists}}%
  \fi%
}


\newenvironment{graded}[1]{}{}
%% 
%% Copyright (C) 2024 by Bart Snapp <bart.snapp@gmail.com> and Jim Fowler <kisonecat@gmail.com>
%% 
%% This work may be distributed and/or modified under the
%% conditions of the LaTeX Project Public License (LPPL), either
%% version 1.3c of this license or (at your option) any later
%% version.  The latest version of this license is in the file:
%% 
%% http://www.latex-project.org/lppl.txt
%% 
%% This work is "maintained" (as per LPPL maintenance status) by
%% Bart Snapp. The source code can be found at:
%% 
%% https://github.com/XimeraProject/ximeraLatex
%% 
%% This work consists of the file ximera.dtx, the associated files
%% under src/, and a Makefile.
%% 
%% Running "make" generates the derived files README, ximera.pdf, ximera.cls, xourse.cls.
%% 
%% Running "make inst" installs the files in the user's TeX tree.
%% 
%% Running "make install" installs the files in the local TeX tree.
%% 
%%
%% End of file `xourse.cls'.
