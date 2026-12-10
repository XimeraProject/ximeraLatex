%%
%% This is file `ximera.cls',
%% generated with the docstrip utility.
%%
%% The original source files were:
%%
%% ximera.dtx  (with options: `classXimera')
%% src/banner.dtx  (with options: `classXimera')
%% src/features.dtx  (with options: `classXimera')
%% src/classoptions.dtx  (with options: `classXimera')
%% src/packages.dtx  (with options: `classXimera')
%% src/hyperref.dtx  (with options: `classXimera')
%% src/suppress.dtx  (with options: `classXimera')
%% src/makeCounter.dtx  (with options: `classXimera')
%% src/pagesetup.dtx  (with options: `classXimera')
%% src/metadata.dtx  (with options: `classXimera')
%% src/macros.dtx  (with options: `classXimera')
%% src/theorems.dtx  (with options: `classXimera')
%% src/enumerate.dtx  (with options: `classXimera')
%% src/proof.dtx  (with options: `classXimera')
%% src/only.dtx  (with options: `classXimera')
%% src/outcomes.dtx  (with options: `classXimera')
%% src/problem.dtx  (with options: `classXimera')
%% src/hints.dtx  (with options: `classXimera')
%% src/abstract.dtx  (with options: `classXimera')
%% src/title.dtx  (with options: `classXimera')
%% src/image.dtx  (with options: `classXimera')
%% src/interactives/javascript.dtx  (with options: `classXimera')
%% src/interactives/include.dtx  (with options: `classXimera')
%% src/interactives/geogebra.dtx  (with options: `classXimera')
%% src/interactives/doenet.dtx  (with options: `classXimera')
%% src/interactives/desmos.dtx  (with options: `classXimera')
%% src/interactives/google.dtx  (with options: `classXimera')
%% src/interactives/graph.dtx  (with options: `classXimera')
%% src/link.dtx  (with options: `classXimera')
%% src/interactives/video.dtx  (with options: `classXimera')
%% src/answer.dtx  (with options: `classXimera')
%% src/choice.dtx  (with options: `classXimera')
%% src/solution.dtx  (with options: `classXimera')
%% src/feedback.dtx  (with options: `classXimera')
%% src/freeresponse.dtx  (with options: `classXimera')
%% src/verbatim.dtx  (with options: `classXimera')
%% src/dialogue.dtx  (with options: `classXimera')
%% src/instructornotes.dtx  (with options: `classXimera')
%% src/xkcd.dtx  (with options: `classXimera')
%% src/foldable.dtx  (with options: `classXimera')
%% src/leash.dtx  (with options: `classXimera')
%% src/interactives/sagemath.dtx  (with options: `classXimera')
%% src/jax.dtx  (with options: `classXimera')
%% src/accordion.dtx  (with options: `classXimera')
%% src/ungraded.dtx  (with options: `classXimera')
%% src/clearEnv.dtx  (with options: `classXimera')
%% src/hideEnv.dtx  (with options: `classXimera')
%% src/localization.dtx  (with options: `classXimera')
%% src/preamble.dtx  (with options: `classXimera')
%% ------------:| ------------------------------------------------------------
%%       ximera:| Simultaneously writing print and online interactive materials
%%       Author:| Jim Fowler and Oscar Levin and Jason Nowell and Wim Obbels and Hans Parshall and Bart Snapp
%%       E-mail:| bart.snapp@gmail.com
%%      License:| Released under the LaTeX Project Public License v1.3c or later
%%          See:| http://www.latex-project.org/lppl.txt
%% 
\NeedsTeXFormat{LaTeX2e}[1999/12/01]
\ProvidesClass{ximera}
 [2024/05/12 v1.5.1
 Simultaneously write print and online interactive materials]


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\let\m\message
\def\w{\m{::}}\def\t{\m{:::}}\def\s{\m{ }}\def\n{\m{^^J}}\def\u{::'}\def\d{'::}\def\v{:::::}
\n
\m{\d.}\s\m{.\u}\w\m{}\m{\v}\s\s\m{\v}\m{}\m{.\v\v\v::::.}\s\m{}\t\n
\s\m{\d.\u}\s\w\t\t\s\t\t\w\m{}\s\s\s\s\s\s\s\t\s\m{\u::}\n
\s\s\t\s\s\w\t\m{}\t\t\m{}\t\m{ ::::\v}\m{.\v:\u}\m{}\m{\u}\m{\d}\n
\s\m{.\u::.}\s\w\t\m{}\t\t\m{}\t\w\s\s\s\s\w\m{}\m{\d.}\s\m{\u}\s\m{\d}\n
\m{.\u}\s\m{\d.}\w\t\s\m{':\u}\s\t\m{\d\v::}\w\s\m{}\m{\d.\u}\s\s\m{\d}\n
\n
\let\w\undefined
\let\t\undefined
\let\s\undefined
\let\n\undefined
\let\u\undefined
\let\d\undefined
\let\v\undefined
\let\m\undefined
%%
%%%%%%%% The following is from features.dtx
%%
%% Single authoritative compilation-backend check; distinct from content visibility.
\newif\ifonline% Actual TeX4ht backend; otherwise PDF.
\onlinefalse% Default: PDF until backend detected.
\ifdefined\HCode
   \onlinetrue
\else
   \onlinefalse
\fi

\newif\ifxmShowCorrectChoiceMarks% Mark correct choices in PDF lists.
\xmShowCorrectChoiceMarkstrue% Default: show marks.
\newif\ifxmShowAnswers% Fill ordinary answer blanks in PDF.
\xmShowAnswerstrue% Default: show answers.
\newif\ifxmDecorateGivenAnswers% Decorate given answers with a labeled box in PDF.
\xmDecorateGivenAnswerstrue% Default: decorate.
\newif\ifxmShowAuthorAttribution% Print activity author attribution.
\xmShowAuthorAttributiontrue% Default: show authors.
\newif\ifxmBreakAfterProblem% Start a new PDF page after a problem.
\xmBreakAfterProblemfalse% Default: keep continuous.
\newif\ifxmShowOnlineProblemNumbers% Display (hierarchical) numbers on online problems.
\xmShowOnlineProblemNumbersfalse% Default: hide numbers.
\newif\ifxmShowHints% Display hints in PDF.
\xmShowHintstrue% Default: show hints.
\newif\ifxmShowSolutions% Display solutions in PDF.
\xmShowSolutionstrue% Default: show solutions.
\newif\ifxmShowFeedback% Display feedback in PDF.
\xmShowFeedbacktrue% Default: show feedback.
\newif\ifxmShowInstructorNotes% Display instructor introductions and notes.
\xmShowInstructorNotestrue% Default: show notes.
\newif\ifxmShowPrompts% Display prompts (from the prompt environment) in PDF.
\xmShowPromptstrue% Default: show prompts.
\newif\ifxmShowFreeResponses% Display nongiven free responses in PDF.
\xmShowFreeResponsestrue% Default: show responses.
\newif\ifxmDecorateGivenFreeResponses% Label given free responses in PDF.
\xmDecorateGivenFreeResponsestrue% Default: label responses.
\newif\ifxmShowOnlyCorrectWordChoice% Print only the correct word-choice option.
\xmShowOnlyCorrectWordChoicefalse% Default: show all choices.
\newif\ifxmShowActivityNumbers% Number activity titles in PDF.
\xmShowActivityNumbersfalse% Default: omit numbers.
\newif\ifxmShowPracticePaths% Print practice file paths in PDF.
\xmShowPracticePathstrue% Default: show paths.
\newif\ifxmShowLearningOutcomes% Display learning outcome lists.
\xmShowLearningOutcomestrue% Default: show outcomes.
\newif\ifxmShowLinkFootnotes% Add URL footnotes to named PDF links.
\xmShowLinkFootnotestrue% Default: add footnotes.
\newif\ifxmShowPrintedAltText% Print image alt text when legacy gate permits.
\xmShowPrintedAltTexttrue% Default: print alt text.
\newif\ifxmStylePrompts% Apply special PDF formatting to visible prompt environments.
\xmStylePromptstrue% Default: style prompts.
\newif\ifxmLoadPreamble% Load the automatic shared LaTeX preamble if present.
\xmLoadPreambletrue% Default: load preamble.
\newif\ifxmLoadPrintstyle% Load the automatic PDF printstyle if present.
\xmLoadPrintstyletrue% Default: load printstyle.
\newif\ifxmShowHtmlOnlyInPdf% Diagnostic only: temporarily allow HTML-only content in PDF (globally or locally).
\xmShowHtmlOnlyInPdffalse% Default: omit; not for permanent use.
\newif\ifxmUseActivitySectionNumbers% Prefix internal section numbers with activity number.
\xmUseActivitySectionNumbersfalse% Default: use ordinary numbers.
\newif\ifxmUseExpandableHints% Render online hints as expandable content.
\xmUseExpandableHintstrue% Default: use expandable hints.

%% Additional presentation switches and internal state
\newif\ifxmIgnoreHiddenIntroSpace% Discard trailing space after a hidden instructor introduction.
\xmIgnoreHiddenIntroSpacefalse% Default: preserve normal spacing.
% Internal state used while processing class options.
\newif\ifxm@handoutRequested% Remember handout selection during option processing.
\xm@handoutRequestedfalse% Default: not selected.
\newif\ifxm@useOnlinePresentationPreset% Apply online-oriented presentation, also for special PDF compilation.
\xm@useOnlinePresentationPresetfalse% Default: ordinary PDF presentation.
\newif\iffirstinlinechoice% Track the first inline word-choice item.
\firstinlinechoicetrue% Default: first item.
\newif\ifxmShowAccordionHeadings% Preserve legacy accordion heading presentation until disclosure migration.
\xmShowAccordionHeadingstrue% Default: print headings.
\newif\ifxm@trackHintDepth% Preserve historical hint-depth tracking until hint cleanup.
\xm@trackHintDepthtrue% Default: track nesting.


%%
%%%%%%%% The following is from classoptions.dtx
%%
\let\xm@instructorNotesOverride\relax% No explicit override; follow the preset.
%%% Options

\DeclareOption{onlineProblemNumbers}{\xmShowOnlineProblemNumberstrue}% Show hierarchical problem numbers online.
\DeclareOption{handout}{% PDF-only handout presentation; HTML export keeps interactive content.
   \xm@handoutRequestedtrue% Handout selected.
   \xmShowCorrectChoiceMarksfalse% Hide marks.
   \xmShowAnswersfalse% Hide answers.
   \xmDecorateGivenAnswersfalse% Print plainly.
   \xmShowSolutionsfalse% Hide solutions.
   \xmShowFeedbackfalse% Hide feedback.
   \xmShowPromptsfalse% Hide prompts.
   \xmShowFreeResponsesfalse% Hide responses.
   \xmShowPracticePathsfalse% Hide paths.
   \xmDecorateGivenFreeResponsesfalse% Omit label.
   \xmShowHintsfalse% Hide hints.
   \xmShowInstructorNotesfalse% Hide notes.
   \xmIgnoreHiddenIntroSpacetrue% Discard trailing space.
   \xmBreakAfterProblemfalse% Continuous problems unless newpage is selected.
}
\DeclareOption{noauthor}{\xmShowAuthorAttributionfalse}% Omit printed author attribution.
% The shared preamble loads during class initialization, so an opt-out
% for it must be available before any author preamble is read.
\DeclareOption{nodefaultpreamble}{\xmLoadPreamblefalse}
\DeclareOption{nodefaultprintstyle}{\xmLoadPrintstylefalse}
\DeclareOption{nooutcomes}{\xmShowLearningOutcomesfalse}% Hide learning outcome lists in PDF.
% Explicit visibility overrides the preset. Hide wins conflicting options.
\DeclareOption{instructornotes}{\let\xm@instructorNotesOverride\xmShowInstructorNotestrue}
\DeclareOption{instructornotes=show}{\let\xm@instructorNotesOverride\xmShowInstructorNotestrue}
\DeclareOption{instructornotes=hide}{\let\xm@instructorNotesOverride\xmShowInstructorNotesfalse}
\DeclareOption{noinstructornotes}{\let\xm@instructorNotesOverride\xmShowInstructorNotesfalse}% Legacy spelling for hide.
\DeclareOption{hints}{\xmShowHintstrue\xm@trackHintDepthfalse}% Show hints.
\DeclareOption{newpage}{\ifxm@handoutRequested\xmBreakAfterProblemtrue\else\xmBreakAfterProblemfalse\fi}% Page break after each problem when using handout.
\DeclareOption{numbers}{\xmShowActivityNumberstrue\xmUseActivitySectionNumberstrue}% Number PDF activity titles and prefix internal section numbers.
\DeclareOption{wordchoicegiven}{\xmShowOnlyCorrectWordChoicetrue}% Replace word choices with their correct option (including the historical HTML class-option behavior).
% Obsolete Go-xake option: accept old source without changing presentation.
\DeclareOption{xake}{\ClassWarningNoLine{ximera}{Obsolete xake option ignored; use the normal PDF/HTML compilation workflow}}
% tikzexport is still used by the LuaXake pdfexport compiler as a preset,
% not as a request to run the obsolete TikZ externalization renderer.
\DeclareOption{tikzexport}{\xm@useOnlinePresentationPresettrue}% Select online presentation preset; not the obsolete externalizer.
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}
% Process in declaration order so handout precedes hints/newpage.
\ProcessOptions\relax
\LoadClass{article}

% Preserve the existing online presentation preset. The author manual
% describes the print options as PDF-only; HTML must keep interactive data.
% Explicit online switches (e.g. onlineProblemNumbers) remain independent.
\ifonline
   \xm@useOnlinePresentationPresettrue% Export selected.
\fi
\ifxm@useOnlinePresentationPreset
   \xmLoadPrintstylefalse% Skip printstyle.
   \xmShowCorrectChoiceMarkstrue% Show marks.
   \xmShowAnswerstrue% Show answers.
   \xmDecorateGivenAnswerstrue% Decorate.
   \xmShowSolutionstrue% Show solutions.
   \xmShowFeedbacktrue% Show feedback.
   \xmShowPromptstrue% Show prompts.
   \xmStylePromptstrue% Restore ordinary PDF prompt styling.
   \xmShowFreeResponsestrue% Show responses.
   \xmShowPracticePathstrue% Show paths.
   \xmDecorateGivenFreeResponsestrue% Label responses.
   \xmShowHintstrue% Show hints.
   \xmShowInstructorNotestrue% Show notes.
   \xmBreakAfterProblemfalse% Keep continuous.
   \xmShowActivityNumbersfalse% Omit numbers.
   \xmUseActivitySectionNumbersfalse% Use ordinary numbers.
   \xmShowLearningOutcomestrue% Show outcomes.
   \xmIgnoreHiddenIntroSpacefalse% Preserve normal spacing.
   \xmShowAccordionHeadingsfalse% Legacy disclosure heading policy until its separate PR.
   \xm@trackHintDepthtrue% Restore legacy hint-depth tracking in export presentation.
\fi

% Apply explicit instructor visibility after all presets.
\xm@instructorNotesOverride

\RequirePackage[makeroom]{cancel}
\RequirePackage[inline]{enumitem}
\RequirePackage[pagestyles]{titlesec}
\RequirePackage{titletoc}
\RequirePackage{titling}
\RequirePackage{url}
\RequirePackage[table]{xcolor}
\RequirePackage{tikz}
\RequirePackage{pgfplots}
\usepgfplotslibrary{groupplots}
\usetikzlibrary{calc}
\RequirePackage{fancyvrb}
\RequirePackage{forloop}
\RequirePackage{environ}% Included to allow saving of environment contents. This does *not* play well with various verbatem environments however and would be great to find a way around utilizing this package. One option is the "Suppress" command included below.
\RequirePackage{amssymb}% Included to have access to math typeset.
\RequirePackage{amsmath}% Included to have access to math typeset.
\RequirePackage{amsthm}%  Included to have access to math typeset.
\RequirePackage{xifthen}% http://ctan.org/pkg/xifthen
\RequirePackage{multido}% http://ctan.org/pkg/multido
\RequirePackage{listings} %% is this required???

\RequirePackage{xkeyval}

\RequirePackage{currfile}
\RequirePackage{comment}
\RequirePackage{gettitlestring}
\RequirePackage{nameref}
\RequirePackage{epstopdf}
\ifdefined\HCode
\RequirePackage{hyperref}
\else
\RequirePackage[pdfpagelabels,colorlinks=true,allcolors=blue!30!black]{hyperref}
\pdfstringdefDisableCommands{\def\hskip{}}%% quiets warning
\fi
\font\dummyft@=dummy \relax
\def\suppress{%
  \begingroup\par
  \parskip\z@
  \offinterlineskip
  \baselineskip=\z@skip
  \lineskip=\z@skip
  \lineskiplimit=\maxdimen
  \dummyft@
  \count@\sixt@@n
  \loop\ifnum\count@ >\z@
    \advance\count@\m@ne
    \textfont\count@\dummyft@
    \scriptfont\count@\dummyft@
    \scriptscriptfont\count@\dummyft@
  \repeat
  \let\selectfont\relax
  \let\mathversion\@gobble
  \let\getanddefine@fonts\@gobbletwo
  \tracinglostchars\z@
  \frenchspacing
  \hbadness\@M}
\def\endsuppress{\par\endgroup}
\newcommand{\Make@Counter}[1]{% This is an internal macro that should probably be depreciated for the below universal macro.
  \@ifundefined{c@#1}% Check to see if counter exists
       {     % If not, create it and set it to 0.
\newcounter{#1}
\setcounter{#1}{0}
}
{%If so, reset to 0.
\setcounter{#1}{0}
}
}

\newcommand{\MakeCounter}[1]{%% Code located in "Utilitymacros.dtx"
  \@ifundefined{c@#1}% Check to see if counter exists
       {     % If not, create it and set it to 0.
\newcounter{#1}
\setcounter{#1}{0}
}
{%If so, reset to 0.
\setcounter{#1}{0}
}
}

\setlength{\parindent}{0pt}
\setlength{\parskip}{5pt}
\oddsidemargin 62pt
\evensidemargin 62pt
\textwidth 345pt
\headheight 14pt

\newcommand{\license}{\excludecomment}

\newcommand{\acknowledgement}{\excludecomment}

\renewcommand{\tag}{\excludecomment}
\everymath{\displaystyle}
\let\prelim\lim
\renewcommand{\lim}{\displaystyle\prelim}
\theoremstyle{definition} % No italic (because this makes also text in TikZ italic !!!)


      \newtheorem{theorem}{\GetTranslation{Theorem}}

      \newtheorem{algorithm}{\GetTranslation{Algorithm}}

      \newtheorem{axiom}{\GetTranslation{Axiom}}

      \newtheorem{claim}{\GetTranslation{Claim}}

      \newtheorem{conclusion}{\GetTranslation{Conclusion}}

      \newtheorem{condition}{\GetTranslation{Condition}}

      \newtheorem{conjecture}{\GetTranslation{Conjecture}}

      \newtheorem{corollary}{\GetTranslation{Corollary}}

      \newtheorem{criterion}{\GetTranslation{Criterion}}

      \newtheorem{definition}{\GetTranslation{Definition}}

      \newtheorem{example}{\GetTranslation{Example}}

      \newtheorem*{explanation}{\GetTranslation{Explanation}}

      \newtheorem{fact}{\GetTranslation{Fact}}

      \newtheorem{lemma}{\GetTranslation{Lemma}}

      \newtheorem{formula}{\GetTranslation{Formula}}

      \newtheorem{idea}{\GetTranslation{Idea}}

      \newtheorem{notation}{\GetTranslation{Notation}}

      \newtheorem{model}{\GetTranslation{Model}}

      \newtheorem{observation}{\GetTranslation{Observation}}

      \newtheorem{proposition}{\GetTranslation{Proposition}}

      \newtheorem{paradox}{\GetTranslation{Paradox}}

      \newtheorem{procedure}{\GetTranslation{Procedure}}

      \newtheorem{remark}{\GetTranslation{Remark}}

      \newtheorem{summary}{\GetTranslation{Summary}}

      \newtheorem{template}{\GetTranslation{Template}}

      \newtheorem{warning}{\GetTranslation{Warning}}
\renewcommand{\theenumi}{\textup{(\alph{enumi})}}
\renewcommand{\labelenumi}{\theenumi}
\renewcommand{\theenumii}{\textup{(\roman{enumii})}}
\renewcommand{\labelenumii}{\theenumii}
\renewcommand{\qedsymbol}{$\blacksquare$}
\renewenvironment{proof}[1][\proofname]
  {\begin{trivlist}\item[\hskip \labelsep \itshape \bfseries #1{}\hspace{2ex}]}
{\qed\end{trivlist}}


%%
%%%%%%%% The following is from only.dtx
%%
\newcommand{\xm@PromptBodyFormat}{\color{gray!50!black}}
\ifonline
        \newenvironment{prompt}{}{}
\else
\newcommand{\xm@promptVisibleBegin}{\bgroup\ifxmStylePrompts\xm@PromptBodyFormat\fi}
\newcommand{\xm@promptVisibleEnd}{\egroup}
\newcommand{\xm@promptHiddenBegin}{\Collect@Body\@gobble}
\newcommand{\xm@promptHiddenEnd}{\ignorespacesafterend}
\newenvironment{prompt}{%
  \ifxmShowPrompts
    \let\xm@promptBegin\xm@promptVisibleBegin
    \let\xm@promptEnd\xm@promptVisibleEnd
  \else
    \let\xm@promptBegin\xm@promptHiddenBegin
    \let\xm@promptEnd\xm@promptHiddenEnd
  \fi
  \xm@promptBegin
}{\xm@promptEnd}
\fi
\newcommand{\xm@HtmlOnlyBodyFormat}{\color{red!50!black}}
\ifonline
\newenvironment{onlyPdf}{\setbox0\vbox\bgroup}{\egroup}
\newenvironment{onlyHtml}{\bgroup}{\egroup}
\newenvironment{onlineOnly}{\bgroup}{\egroup}
\else
\newenvironment{onlyPdf}{\bgroup}{\egroup}
  \ifdefined\xmPrintHtmlOnlyAlsoInPdf
    \xmShowHtmlOnlyInPdftrue
  \fi
  \newcommand{\xm@htmlOnlyVisibleBegin}{\bgroup\xm@HtmlOnlyBodyFormat}
  \newcommand{\xm@htmlOnlyHiddenBegin}{\setbox0\vbox\bgroup}
  \newcommand{\xm@htmlOnlyEnvBegin}{%
    \ifxmShowHtmlOnlyInPdf
      \let\xm@htmlOnlyBegin\xm@htmlOnlyVisibleBegin
    \else
      \let\xm@htmlOnlyBegin\xm@htmlOnlyHiddenBegin
    \fi
    \xm@htmlOnlyBegin
  }
  \newenvironment{onlyHtml}{\xm@htmlOnlyEnvBegin}{\egroup}
  \newenvironment{onlineOnly}{\xm@htmlOnlyEnvBegin}{\egroup}
\fi


\ifonline
\newcommand{\pdfOnly}[1]{}
\newcommand{\htmlOnly}[1]{#1}
\else
  \newcommand{\pdfOnly}[1]{#1}
  \newcommand{\htmlOnly}[1]{%
    \ifxmShowHtmlOnlyInPdf
      \expandafter\@firstofone
    \else
      \expandafter\@gobble
    \fi
    {\bgroup\xm@HtmlOnlyBodyFormat#1\egroup}%
  }
\fi

\providecommand{\ifonlineTF}[2]{\htmlOnly{#1}\pdfOnly{#2}}
%%
%%%%%%%% The following is from outcomes.dtx
%%
\newcommand{\preOutcomeLine}{\item }% Default: item before each outcome.
\newcommand{\postOutcomeLine}{}% Default: no trailing markup.
\newcommand{\preOutcomeBlock}{After completing this content, students should be able to: \begin{itemize}}% Default: introduction and itemized list.
\newcommand{\postOutcomeBlock}{\end{itemize} So go forth and learn!}% Default: close list and encouragement.

\newcommand{\outcomeHeader}{Goals for this Section}% Default: online goals heading.
% ximera.4ht defines \xm@outcomeHtmlBegin and replaces the begin/end hooks.
% Keep the HTML outcomeBlock customization point available before the author
% preamble; its adapter implementation is installed before rendering.
\newcommand{\xm@outcomeBegin}{}
\newcommand{\xm@outcomeEnd}{}
\ifonline
   \providecommand{\outcomeBlock}{\xm@outcomeHtmlBegin}
\fi

\newwrite\outcomefile
\immediate\openout\outcomefile=\jobname.oc
% ximera.cfg replaces \outcome for HTML metadata/inline outcome markup.
\newcommand{\outcome}[1]{%
   \immediate\write\outcomefile{\expandafter\unexpanded\expandafter{\preOutcomeLine #1} \expandafter\unexpanded\expandafter{\postOutcomeLine}}
}

\newcommand{\xm@renderOutcomes}[1]{%
   \xm@outcomeBegin
   \expandafter\preOutcomeBlock
   \input{#1}%
   \postOutcomeBlock
   \xm@outcomeEnd
}
\newcommand{\displayOutcomes}[1][]{%
   \immediate\closeout\outcomefile
   \ifxmShowLearningOutcomes
      \IfFileExists{\currfiledir\currfilebase.oc}%
         {\xm@renderOutcomes{\currfiledir\currfilebase.oc}}%
         {\IfFileExists{\currfilebase.oc}%
            {\xm@renderOutcomes{\currfilebase.oc}}%
            {No outcome file found.}}%
   \fi
}

%%
%%%%%%%% The following is from problem.dtx
%%
\newcommand{\hang}{% top theorem decoration
  \begingroup%
  \setlength{\unitlength}{.005\linewidth}% \linewidth/200
\begin{picture}(0,0)(1.5,0)%
  \linethickness{1pt} \color{black!50}%
  \put(-3,2){\line(1,0){206}}% Top line
  \multido{\iA=2+-1,\iB=50+-10}{5}{% Top hangs
\color{black!\iB}%
\put(-3,\iA){\line(0,-1){1}}% Top left hang
  }%
\end{picture}%
  \endgroup%
}%
\newcommand{\hung}{% bottom theorem decoration
  \nobreak
  \begingroup%
\setlength{\unitlength}{.005\linewidth}% \linewidth/200
\begin{picture}(0,0)(1.5,0)%
  \linethickness{1pt} \color{black!50}%
  \put(60,0){\line(1,0){143}}% Bottom line
  \multido{\iA=0+1,\iB=50+-10}{5}{% Bottom hangs
\color{black!\iB}%
\put(203,\iA){\line(0,1){1}}% Bottom right hang
\put(\iB,0){\line(60,0){10}}% Left fade out
  }%
\end{picture}%
  \endgroup%
}%
\MakeCounter{Iteration@probCnt}
\MakeCounter{problem}
\newcommand{\problemNumber}{
\ifcsname c@depth\Roman{problem@Depth}Count\endcsname% Check to see if counter exists
%If so, do nothing.
\else
%If not, create it.
\expandafter\newcounter{depth\Roman{problem@Depth}Count}
\expandafter\setcounter{depth\Roman{problem@Depth}Count}{0}
\fi

\expandafter\stepcounter{depth\Roman{problem@Depth}Count}
\arabic{depthICount}% The first problem depth, what use to be |\theproblem|.

\forloop{Iteration@probCnt}{2}{\arabic{Iteration@probCnt} < \numexpr \value{problem@Depth} + 1 \relax}{%
.\expandafter\arabic{depth\Roman{Iteration@probCnt}Count}% Get the problem number of the next depth level and append it with a ".".
}
}
%%%%%% Configure various problem environment commands
\Make@Counter{problem@Depth}
%%%% Configure environments start content
\newcommand{\problemEnvironmentStart}[2]{%
\stepcounter{problem@Depth}% Started a problem, so we've sunk another problem layer.
\def\spaceatend{#1}%
\begin{trivlist}%
\item[\hskip\labelsep\sffamily\bfseries\GetTranslation{#2} \problemNumber% Determine the correct number of the problem, and the format of that number.
]%
\slshape
}
%%%%% Configure environments end content %%%%%%
\newcommand{\problemEnvironmentEnd}{%This configures all the end content for a problem.
\stepcounter{problem@Depth}
\ifcsname c@depth\Roman{problem@Depth}Count\endcsname
\expandafter\ifnum\expandafter\value{depth\Roman{problem@Depth}Count}>0
\expandafter\setcounter{depth\Roman{problem@Depth}Count}{0}
\fi
\fi
\addtocounter{problem@Depth}{-2}% Exited a problem so we've exited a problem layer. Need -2 because we steppped once at the start to check for needing a depth-level count reset.
\ifxmBreakAfterProblem\newpage\fi
\end{trivlist}
}
%% Add a simple command that handles all the problem creation aspects:
\newcommand{\createProblemEnv}[2]{% This is a nice command to define a new problem-like environment for a content-author.
\newenvironment{#1}[1][2in]%
{%Env start code
\problemEnvironmentStart{#1}{#2}
}
{%Env end code
\problemEnvironmentEnd
}
}

%%%% Now populate the old environment names

\createProblemEnv{problem}{Problem}
\createProblemEnv{exercise}{Exercise}
\createProblemEnv{exploration}{Exploration}
\createProblemEnv{question}{Question}
%%
%%%%%%%% The following is from hints.dtx
%%
\newcounter{hintLevel}
\setcounter{hintLevel}{0}
\newcommand{\xm@HintLabelFormat}{\small\slshape\bfseries \GetTranslation{Hint}:\hspace{2ex}}
\newcommand{\xm@HintBodyFormat}{\small\slshape}
\newcommand{\xm@hintVisibleEnd}{\end{trivlist}}
\newcommand{\xm@hintHiddenEnd}{\egroup\ignorespacesafterend}
\newenvironment{hint}{
  \ifxmShowHints
    \let\xm@hintEnd\xm@hintVisibleEnd
    \begin{trivlist}\item[\hskip \labelsep\xm@HintLabelFormat]
    \xm@HintBodyFormat
  \else
    \let\xm@hintEnd\xm@hintHiddenEnd
    \setbox0\vbox\bgroup
  \fi
  \ifxm@trackHintDepth\stepcounter{hintLevel} \fi
}{
  \xm@hintEnd
  \ifxm@trackHintDepth\addtocounter{hintLevel}{-1} \fi
}

\let\abstract\relax
\let\endabstract\relax
\NewEnviron{abstract}{\protected@xdef\theabstract{\BODY}}
%%
%%%%%%%% The following is from title.dtx
%%
\let\@emptyauthor\@author
\def\@authorfootnote{\gdef\@thefnmark{}\@footnotetext}
\def\author#1{\gdef\@author{#1}}
\def\@author{\@latex@warning@no@line{No \noexpand\author given}}
\def\and{and }

\let\title\relax
\newcommand{\title}[1][]{{\protected@xdef\@pretitle{#1}}\protected@xdef\@title}

\title{}

\newcounter{titlenumber}
\renewcommand{\thetitlenumber}{\arabic{titlenumber}}
\setcounter{titlenumber}{0}

\newpagestyle{main}{
\sethead[\textsl{\ifxmShowActivityNumbers\thetitlenumber\hspace{1em}\fi\@title}][][] % even
{}{}{\textsl{\ifxmShowActivityNumbers\thetitlenumber\hspace{1em}\fi\@title}} % odd
\setfoot[\thepage][][] % even
{}{}{\thepage} % odd
}
\pagestyle{main}
\renewcommand\maketitle{%
  \addtocounter{titlenumber}{1}%
  {\flushleft\large\bfseries \@pretitle\par\vspace{-1em}}
  {\flushleft\LARGE\bfseries {\ifxmShowActivityNumbers\thetitlenumber\fi}{\ifxmShowActivityNumbers\hspace{1em}\else\hspace{0em}\fi}\@title \par }
  \phantomsection%
  \ifxmShowActivityNumbers\addcontentsline{toc}{section}{\thetitlenumber~\@title}\else\addcontentsline{toc}{section}{\@title}\fi
  \vskip .6em\noindent\textit\theabstract\setcounter{problem}{0}\setcounter{section}{0}\setcounter{subsection}{0}\par\vspace{2em}
  %\ifnooutcomes\else\let\thefootnote\relax\footnote{Learning outcomes: \theoutcomes}\fi% Depreciated with new outcome mechanism.
  \ifxmShowAuthorAttribution\@authorfootnote{Author(s):~\@author}\fi
  \aftergroup\@afterindentfalse
  \aftergroup\@afterheading}

\let\xm@baseThesection\thesection
\let\xm@baseThesubsection\thesubsection
\renewcommand{\thesection}{\ifxmUseActivitySectionNumbers\arabic{titlenumber}.\arabic{section}\else\xm@baseThesection\fi}
\renewcommand{\thesubsection}{\ifxmUseActivitySectionNumbers\arabic{titlenumber}.\arabic{section}.\arabic{subsection}\else\xm@baseThesubsection\fi}

\def\activitystyle{}
\newcounter{sectiontitlenumber}
\setcounter{secnumdepth}{2}
\setcounter{tocdepth}{2}
\newcommand\chapterstyle{%
  \def\activitystyle{activity-chapter}
  \def\maketitle{%
    \addtocounter{titlenumber}{1}%
                    {\flushleft\small\sffamily\bfseries\@pretitle\par\vspace{-1.5em}}%
                    {\flushleft\LARGE\sffamily\bfseries\thetitlenumber\hspace{1em}\@title \par }%
                    {\vskip .6em\noindent\textit\theabstract\setcounter{problem}{0}\setcounter{section}{0}}%
                    \par\vspace{2em}
                    \phantomsection\addcontentsline{toc}{section}{\textbf{\thetitlenumber\hspace{1em}\@title}}%
}}

\newcommand\sectionstyle{%
  \def\activitystyle{activity-section}
  \def\maketitle{%
    \addtocounter{section}{1}
    \setcounter{sectiontitlenumber}{\value{section}}
    {\flushleft\small\sffamily\bfseries\@pretitle\par\vspace{-1.5em}}%
    {\flushleft\Large\sffamily\bfseries\thetitlenumber.\thesectiontitlenumber\hspace{1em}\@title \par}%
    {\vskip .6em\noindent\textit\theabstract\setcounter{subsection}{0}}%
    \par\vspace{2em}
    \phantomsection\addcontentsline{toc}{section}{\thetitlenumber.\thesectiontitlenumber\hspace{1em}\@title}%
 \renewcommand\section{\@startsection{subsection}{2}{\z@}%
                                       {-3.25ex\@plus -1ex \@minus -.2ex}%
                                       {1.5ex \@plus .2ex}%
                                       {\normalfont\large\bfseries}}

 \renewcommand\subsection{\@startsection{subsubsection}{3}{\z@}%
                                          {-3.25ex\@plus -1ex \@minus -.2ex}%
                                          {1.5ex \@plus .2ex}%
                                          {\normalfont\normalsize\bfseries}}

}}

\ifxm@useOnlinePresentationPreset%% allows xake to handle \chapterstyle and \sectionstye
\renewcommand\chapterstyle{\def\activitystyle{chapter}}
\renewcommand\sectionstyle{\def\activitystyle{section}}
\else
\fi

%%
%%%%%%%% The following is from image.dtx
%%
\providecommand{\xmDefaultGraphicsPath}{/xmPictures}
\graphicspath{  %% When looking for images,
{./}            %% look here first,
{.\xmDefaultGraphicsPath/}   %% then look for a pictures folder,
{..\xmDefaultGraphicsPath/}   %% then look for a pictures folder,
{../..\xmDefaultGraphicsPath/}   %% then look for a pictures folder,
{../../..\xmDefaultGraphicsPath/}   %% then look for a pictures folder,
}
\NewEnviron{image}[1][3in]{%
  \begin{center}\resizebox{#1}{!}{\BODY}\end{center}% resize and center
}
\newcommand{\alt}[1]{}       %% Deprecated

\providecommand\xmaltprint{}
%% use \undef\xmaltprint to NOT have \xmalt output in the PDF
\newcommand{\xmalt}[1]{%     %% see infra for HTML implementation;  2026, J. Kuan
  \ifxmShowPrintedAltText\ifdefined\xmaltprint%
     {\footnotesize\color{gray}Alt text: #1}%
  \fi\fi%
}


\DefineVerbatimEnvironment{javascript}{Verbatim}{numbers=left,frame=lines,label=JavaScript,labelposition=topline}


\def\js#1{\mbox{\texttt{\detokenize{#1}}}}


\define@key{interactive}{id}{\def\interactive@id{#1}}
\setkeys{interactive}{id=}
\newcommand{\includeinteractive}[2][]{
\setkeys*{interactive}{#1}%
\ifthenelse{\equal{\interactive@id}{}}{}{\recordvariable{\interactive@id}}
Interactive
}

\newcommand{\geogebra}[3]{GeoGebra link: \url{https://www.geogebra.org/m/#1}}
\newcommand{\doenet}[3]{Doenet link: \url{https://beta.doenet.org/activityViewer/#1}}%
\newcommand{\desmos}[3]{Desmos link: \url{https://www.desmos.com/calculator/#1}}
\newcommand{\desmosThreeD}[3]{Desmos3D link: \url{https://www.desmos.com/3d/#1}}
\newcommand{\googleSheet}[5]{%
  Google Spreadsheet link: \expandafter\url{\detokenize{https://docs.google.com/spreadsheets/d/#1}}%
}


\newcommand{\graph}[2][]{\text{Graph of $#2$}}


%%
%%%%%%%% The following is from link.dtx
%%
\newcommand{\xm@linkFootnoteText}[2]{See #1 at \url{#2}}% Default printed link footnote text.
%% \link[name]{url}   (opens in new tab)
%% \link*[name]{url}   (opens in *same* tab)  (this was default behaviour for \link till 2025/06))
%%  In PDF  \link[name]{url} uses \href but adds a Footnote with the url
%%  The footnote is not added after  \let\xmLinkHasFootnote\undefined
\def\xmLinkHasFootnote{1}

% PDF implementation; ximera.4ht supplies the HTML renderer.
% Argument specification {s o m}:
% s (#1): optional star, tested with \IfBooleanTF in the HTML adapter.
% o (#2): optional bracketed link text, tested with \IfNoValueTF.
% m (#3): mandatory destination URL in braces.
% Omitted link text displays the URL itself; empty brackets are explicit text.
% The star is accepted but has no effect on PDF rendering.
\NewDocumentCommand{\link}{s o m}{%
   \IfNoValueTF{#2}%
      {\url{#3}}%
      {\href{#3}{#2}\ifxmShowLinkFootnotes\ifdefined\xmLinkHasFootnote\footnote{\xm@linkFootnoteText{#2}{#3}}\fi\fi}%
}
\newcommand{\youtube}[1]{YouTube link: \url{https://www.youtube.com/watch?v=#1}}
%%
%%%%%%%% The following is from answer.dtx
%%

\ifonline
\newcommand{\recordvariable}[1]{}
\else
\newwrite\idfile
\immediate\openout\idfile=\jobname.ids
\newcommand{\recordvariable}[1]{\ifthenelse{\equal{#1}{}}{}{\immediate\write\idfile{var #1;}}}
\fi
\define@key{answer}{given}[true]{\def\ans@given{#1}}
\define@key{answer}{tolerance}{\def\ans@tol{#1}}
\define@key{answer}{validator}{}
\define@key{answer}{id}{\def\ans@id{#1}}
\define@key{answer}{format}{}
\define@key{answer}{onlinenoinput}[false]{}
\define@key{answer}{onlineshowanswerbutton}[false]{}
\setkeys{answer}{id=,given=false,onlinenoinput=false,onlineshowanswerbutton=false}

\newcommand{\answerFormatLength}{2cm}

\newcommand{\answerFormatDots}[1]{\ldots\ldots}
\newcommand{\answerFormatLine}[1]{\protect\rule{\answerFormatLength}{0.4pt}}
\newcommand{\answerFormatFlexibleLine}[1]{\protect\rule{\widthof{$#1$}*2}{0.4pt}}
\newcommand{\answerFormatFlexibleBox}[1]{\fbox{\scalebox{2}{\phantom{$#1$}}}}

\newcommand{\answerFormatPlain}[1]{\ensuremath{#1}}
\newcommand{\answerFormatBlue}[1]{\color{blue}\ensuremath{#1}}
\newcommand{\answerFormatBoxed}[1]{\fbox{\ensuremath{#1}}}
\newcommand{\answerFormatBoxedGiven}[1]{\underset{\scriptstyle\mathrm{given}}{\fbox{\ensuremath{#1}}}}

\let\handoutAnswerFormat\answerFormatDots
\let\defaultAnswerFormat\answerFormatBlue
\let\givenAnswerFormat\answerFormatBoxedGiven

\newcommand{\answer}[2][]{%
\ifmmode%
\setkeys{answer}{#1}%
\recordvariable{\ans@id}
\ifthenelse{\boolean{\ans@given}}
{% Start then statement
\ifxmDecorateGivenAnswers
\givenAnswerFormat{#2} %% in case the argument helps formatting
\else
#2
\fi
}% End then statement
{% Start else statement
\ifxmShowAnswers
\defaultAnswerFormat{#2} %% in case the argument helps formatting
\else
\handoutAnswerFormat{#2} %% in case the argument helps formatting
\fi
}% End else statement
\else%
\GenericError{\space\space\space\space}% Throw an error based on... something? -- Jason
{Attempt to use \@backslashchar answer outside of math mode}
{See https://github.com/ximeraProject/ximeraLatex for explanation.}
{Need to use either inline or display math.}%
\fi
}
%%
%%%%%%%% The following is from choice.dtx
%%
\define@key{choice}{value}[]{\def\choice@value{#1}}
\define@boolkey{choice}{correct}[true]{\def\choice@correct{#1}}
\define@key{multipleChoice}{id}{\def\mc@id{#1}}
\define@key{otherchoice}{value}[]{\def\otherchoice@value{#1}}
\define@boolkey{otherchoice}{correct}[true]{\def\otherchoice@correct{#1}}
\setkeys{choice}{correct=false,value=}
\setkeys{multipleChoice}{id=}
\setkeys{otherchoice}{correct=false,value=}
\newcommand{\xm@finishChoice}[1]{%
  \ifthenelse{\boolean{\choice@correct}}{%
    \ifxmShowCorrectChoiceMarks
      #1%
    \fi
    \setkeys{choice}{correct=false}%
  }{}%
}
\newcommand{\choice}[2][]{%
\setkeys{choice}{#1}%
\item{#2}
\xm@finishChoice{\,\checkmark\,}%
}

\newcommand{\choiceEXP}[2][]{%
\expandafter\setkeys\expandafter{choice}{#1}%
\item{#2}
\xm@finishChoice{\,\checkmark\,}%
}

\newcommand{\otherchoice}[2][]{%
\ignorespaces%
\setkeys{otherchoice}{#1}%
\ifthenelse{\boolean{\otherchoice@correct}}%
{% Start then result
#2\ignorespaces\setkeys{otherchoice}{correct=false}\ignorespaces%
}% End then result
{}% Start/End else result
\ignorespaces%
}%
\newcommand{\inlinechoice}[2][]{%
\setkeys{choice}{#1}%
\iffirstinlinechoice
(\hspace{-.25em}
\firstinlinechoicefalse
\else
/
\fi
#2
\xm@finishChoice{\checkmark\ignorespaces}%
\hspace{-.25em}\ignorespaces%
}


\newenvironment{multipleChoice}[1][]
{% Environment Start Code
\setkeys{multipleChoice}{#1}%
\recordvariable{\mc@id}%
\begin{trivlist}
\item[\hskip \labelsep\small\bfseries \GetTranslation{Multiple Choice}:]\hfil
\begin{enumerate}
}% Note this means that \item has to be the first line after \begin{multipleChoice}.
{% Environment End Code
\end{enumerate}
\end{trivlist}
}

\newenvironment{multipleChoice@}[1][]{}{)}


\ifonline
  \expandafter\@firstoftwo
\else
  \expandafter\@secondoftwo
\fi
{\let\xm@ifShowOnlyCorrectWordChoice\ifxmShowOnlyCorrectWordChoice}
{\def\xm@ifShowOnlyCorrectWordChoice{\ifxmShowOnlyCorrectWordChoice}}
\newcommand{\wordChoice}[1]{%
\let\choicetemp\choice% Assign a "choicetemp" command to duplicate choice.
\xm@ifShowOnlyCorrectWordChoice% Select the legacy or independent presentation.
\let\choice\otherchoice%
#1
\else% If it isn't the regular "choice" command should work.
\let\choice\inlinechoice%
\begin{multipleChoice@}%
#1%
\end{multipleChoice@}%
\fi%
\let\choice\choicetemp% Now that choicetmp has been manipulated to what we want, replace choice with it.
}%


\newenvironment{selectAll}[1][]
{\begin{trivlist}\item[\hskip \labelsep\small\bfseries \GetTranslation{Select All Correct Answers}:]\hfil\begin{enumerate}}
    {\end{enumerate}\end{trivlist}}



%%
%%%%%%%% The following is from solution.dtx
%%
\newcommand{\xm@SolutionLabelFormat}{\bfseries \GetTranslation{Solution}:\hspace{2ex}}
\newcommand{\xm@SolutionBodyFormat}{}
\newcommand{\xm@solutionVisibleEnd}{\end{trivlist}}
\newcommand{\xm@solutionHiddenEnd}{\egroup}
\ifonline
  \expandafter\@firstoftwo
\else
  \expandafter\@secondoftwo
\fi
{\let\xm@ifShowSolutions\ifxmShowSolutions}
{\def\xm@ifShowSolutions{\ifxmShowSolutions}}
\newenvironment{solution}{%
  \xm@ifShowSolutions
    \let\xm@solutionEnd\xm@solutionVisibleEnd
    \begin{trivlist}
    \item[\hskip \labelsep\xm@SolutionLabelFormat]
    \xm@SolutionBodyFormat
  \else
    \let\xm@solutionEnd\xm@solutionHiddenEnd
    \setbox0\vbox\bgroup
  \fi
}{\xm@solutionEnd}

%%
%%%%%%%% The following is from feedback.dtx
%%
\newcommand{\PH@Command}{}
\newenvironment{validator}[1][]{
\def\PH@Command{#1}% Use PH@Command to hold the content and be a target for "\expandafter" to expand once.
\mbox{\texttt{\detokenize\expandafter{\PH@Command}}}% Now expand PH@Command once and then detokenize.
}{}
\newcommand{\xm@FeedbackLabelFormat}[1]{%
  \small\slshape\bfseries \GetTranslation{Feedback}%
  \ifonlineTF{(\texttt{\expandafter\detokenize\expandafter{#1}})}%
             {(\expandafter\texttt{#1})}:%
  \hspace{2ex}%
}
\newcommand{\xm@FeedbackBodyFormat}{\small\slshape}
\newcommand{\xm@feedbackVisibleEnd}{\end{trivlist}}
\newcommand{\xm@feedbackHiddenEnd}{\egroup}
\newenvironment{feedback}[1][attempt]{%
  \ifxmShowFeedback
    \let\xm@feedbackEnd\xm@feedbackVisibleEnd
    \edef\PH@Command{\GetTranslation{#1}}%
    \begin{trivlist}
    \item[\hskip \labelsep\xm@FeedbackLabelFormat{\PH@Command}]\xm@FeedbackBodyFormat
  \else
    \let\xm@feedbackEnd\xm@feedbackHiddenEnd
    \setbox0\vbox\bgroup
  \fi
}{\xm@feedbackEnd}

%%
%%%%%%%% The following is from freeresponse.dtx
%%
\newboolean{given} %% required for freeResponse
\setboolean{given}{true} %% could be replaced by a key=value pair later if needed

\newcommand{\xm@FreeResponseLabelFormat}{\bfseries \GetTranslation{Free Response}:\hspace{2ex}}
\newcommand{\xm@GivenFreeResponseLabelFormat}{\bfseries \GetTranslation{Free Response (Given)}:\hspace{2ex}}
\newcommand{\xm@FreeResponseBodyFormat}{}
\newcommand{\xm@freeResponseVisibleEnd}{\end{trivlist}}
\newcommand{\xm@freeResponseHiddenEnd}{\egroup}
\newenvironment{freeResponse}[1][false]{%
  \ifthenelse{\boolean{#1}}{%
    \let\xm@freeResponseEnd\xm@freeResponseVisibleEnd
    \begin{trivlist}
    \ifxmDecorateGivenFreeResponses
      \item[\hskip \labelsep\xm@GivenFreeResponseLabelFormat]
    \else
      \item
    \fi
    \xm@FreeResponseBodyFormat
  }{%
    \ifxmShowFreeResponses
      \let\xm@freeResponseEnd\xm@freeResponseVisibleEnd
      \begin{trivlist}
      \item[\hskip \labelsep\xm@FreeResponseLabelFormat]
      \xm@FreeResponseBodyFormat
    \else
      \let\xm@freeResponseEnd\xm@freeResponseHiddenEnd
      \setbox0\vbox\bgroup
    \fi
  }%
}{\xm@freeResponseEnd}


\DefineVerbatimEnvironment{code}{Verbatim}{numbers=left,frame=lines,label=Code,labelposition=topline}
\DefineVerbatimEnvironment{python}{Verbatim}{numbers=left,frame=lines,label=Python,labelposition=topline}
\DefineVerbatimEnvironment{javascriptCode}{Verbatim}{numbers=left,frame=lines,label=JavaScript,labelposition=topline}
%%% On the web, translate verbatim and lstlisting blocks into |<pre>|
%%% elements.
%%%    \begin{macrocode}
%%%<*cfgXimera>
%%\ConfigureEnv{verbatim}{\ifvmode\IgnorePar\fi\EndP\HCode{<pre style="white-space: pre; background-color: lightgray;" >}}{\ifvmode\IgnorePar\fi\EndP\HCode{</pre>}}{}{}
%%\ConfigureEnv{lstlisting}{\ifvmode\IgnorePar\fi\EndP\HCode{<pre>}}{\ifvmode\IgnorePar\fi\EndP\HCode{</pre>}}{}{}
%%%</cfgXimera>
%%%    \end{macrocode}
\newenvironment{dialogue}{%
   \renewcommand\descriptionlabel[1]{\hspace{\labelsep}\textbf{##1:}}
   \begin{description}%
}{%
   \end{description}%
}
%%
%%%%%%%% The following is from instructornotes.dtx
%%

\newcommand{\xm@InstructorIntroLabelFormat}{\bfseries \GetTranslation{Instructor Introduction}:\hspace{2ex}}
\newcommand{\xm@InstructorNotesLabelFormat}{\bfseries \GetTranslation{Instructor Notes}:\hspace{2ex}}
\newcommand{\xm@InstructorBodyFormat}{}
\newcommand{\xm@AfterInstructorBlock}{\par\addvspace{.5ex}\nobreak\noindent\hung}
\newcommand{\xm@instructorVisibleEnd}{ \end{trivlist}\xm@AfterInstructorBlock}
\newcommand{\xm@instructorHiddenEnd}{\egroup}
\newcommand{\xm@instructorHiddenIntroEnd}{\egroup\ignorespacesafterend}
\ifonline
  \expandafter\@firstoftwo
\else
  \expandafter\@secondoftwo
\fi
{\let\xm@ifShowInstructorNotes\ifxmShowInstructorNotes}
{\def\xm@ifShowInstructorNotes{\ifxmShowInstructorNotes}}
\newcommand{\xm@instructorBegin}[2]{%
  \xm@ifShowInstructorNotes
    \let\xm@instructorEnd\xm@instructorVisibleEnd
    \begin{trivlist}
    \item[\hskip \labelsep#1]
    \xm@InstructorBodyFormat
  \else
    \let\xm@instructorEnd#2%
    \setbox0\vbox\bgroup
  \fi
}
\newenvironment{instructorIntro}{%
  \ifxmIgnoreHiddenIntroSpace
    \let\xm@introHiddenEnd\xm@instructorHiddenIntroEnd
  \else
    \let\xm@introHiddenEnd\xm@instructorHiddenEnd
  \fi
  \xm@instructorBegin{\xm@InstructorIntroLabelFormat}{\xm@introHiddenEnd}%
}{\xm@instructorEnd}
\newenvironment{instructorNotes}{%
  \xm@instructorBegin{\xm@InstructorNotesLabelFormat}{\xm@instructorHiddenEnd}%
}{\xm@instructorEnd}

\newcommand{\xkcd}[1]{#1}

\colorlet{textColor}{black} % since textColor is referenced below
\colorlet{background}{white} % since background is referenced below

%% pretty-foldable
\newenvironment{foldable}{%
}{%
}

%% pretty-expandable
%% Overwritten in .4ht, but probably also in accordion!
\ifdefined\xmNotExpandableAsAccordion
\newenvironment{expandable}{}{}
\else
\newenvironment{expandable}[2]{}{}
\fi

\newcommand{\unfoldable}[1]{#1}


\newenvironment{leash}[1]{%
}{%
}


\IfFileExists{sagetex.sty}{\RequirePackage{sagetex}}{}

\DefineVerbatimEnvironment{sageCell}{Verbatim}{numbers=left,frame=lines,label=SAGE,labelposition=topline}

\DefineVerbatimEnvironment{sageOutput}{Verbatim}{numbers=left,frame=lines,label=SAGE-Output,labelposition=topline}


%% Pre-202412: .jax file written in non-\HCode, and in a next run inserted by ximera.cfg in .html file
%% Post-202501: .mjax file written only in \HCode, and in luaxake post-processing inserted in .html file
%%   ( used luaxake rather than sed ...)
\newwrite\myfile
\ifdefined\HCode
\immediate\openout\myfile=\jobname.xmjax

%% From |only.dtx| we must also create |prompt| on the MathJax side.
\immediate\write\myfile{\unexpanded{\newenvironment}{prompt}{}{}}

%% Write all newcommands to .xmjax file, that will be included in the .html via luaxake
\let\@oldargdef\@argdef
\long\def\@argdef#1[#2]#3{%
\immediate\write\myfile{\unexpanded{\newcommand}{\unexpanded{#1}}[\unexpanded{#2}]{\unexpanded{#3}}}%
\@oldargdef#1[#2]{#3}%
}

%% Same for \DeclareMathOperator
\let\@OldDeclareMathOperator\DeclareMathOperator
\renewcommand{\DeclareMathOperator}[2]{\@OldDeclareMathOperator{#1}{#2}\immediate\write\myfile{\unexpanded{\DeclareMathOperator}{\unexpanded{#1}}{\unexpanded{#2}}}}

\fi

%%
%%%%%%%% The following is from accordion.dtx
%%

\colorlet{textColor}{black} % since textColor is referenced below
\colorlet{background}{white} % since background is referenced below

%% accordion container
\newenvironment{accordion}{%
}{%
}
%% pretty-accordion
\def\xm@accordionItemHeadingFormat#1{\paragraph{#1}}
\newenvironment{accordion-item}[1][]{%
  \ifxmShowAccordionHeadings\xm@accordionItemHeadingFormat{#1}\fi
}{%
}

\newenvironment{ungraded}{}{}
\newcommand{\clearEnv}[1]{
    %% Syntax: \clearEnv{envName}
    %   #1 is envName is the name of the environment you want to clear. This will (re)define the
    %       begin and end environments, as well as the internal counter from \newtheoremenv to \relax.
    \expandafter\let\csname #1\endcsname\relax
    \expandafter\let\csname end#1\endcsname\relax
    \expandafter\let\csname c@#1\endcsname\relax
    }

\newcommand{\hideEnv}[2][]{
    %% Syntax: \hideEnv[NewCode]{environmentName}

    \expandafter\def\csname temp@#2\endcsname\csname #2\endcsname
    \expandafter\def\csname temp@end#2\endcsname\csname end#2\endcsname
    \expandafter\def\csname#2\endcsname{
        \ifnum\value{depth@Check}<1
        Suppress Should start here.
        \suppress
        \fi
        \stepcounter{depth@Check}

        }
    \expandafter\def\csname end#2\endcsname{
        \addtocounter{depth@Check}{-1}
        \ifnum\value{depth@Check}<1
        Suppress Should End Here.
        \endsuppress
        \fi

    \noexpand{#1}
    }
    }

%%% This section builds the meta commands that support the various language implementations.
%%% Each new language is added by adding a new file named (languageName).sty in the localization folder.
%%%   e.g. to add french you would add a french.sty file in the localization folder.
%%% This file is a list of translations of the relevant environment words.
%%%   The best way to do add a new language is to:
%%%       1) copy the english.sty file contents
%%%       2) replace the second entry in each \addTranslation command
%%%           with the translation of the word in the first entry.
\AddToHook{begindocument/before}{\@ifpackageloaded{babel}{% Only load the translations package if babel is actually loaded.
\RequirePackage{translations}
%%% Now load the relevant dictionary file;
\IfFileExists{xmDictionary-\localename.trsl}{%
    % If it exists, load it on babel.
    \input{xmDictionary-\localename.trsl}
}{% If it doesn't exist, report a warning
    \PackageWarning{Localization}{I don't see a dictionary file anywhere for your language, it should be named: xmDictionary-\localename.trsl}
}

\let\selectlanguageOLD\selectlanguage
\renewcommand{\selectlanguage}[1]{
    \selectlanguageOLD{#1}
    \IfFileExists{xmDictionary-#1.trsl}{%
        % If it exists, load it on babel.
        \input{xmDictionary-\localename.trsl}
    }{% If it doesn't exist, report a warning
        \PackageWarning{Localization}{I don't see a dictionary file anywhere for your language, it should be named: xmDictionary-#1.trsl}
    }
}
}% End of 'if babel package loaded' section.
{% If babel package isn't loaded, we don't need any of the translation support, just make the '\GetTranslation' return the default.
\providecommand{\GetTranslation}[1]{#1}% A little hacky to make sure the theorem environments are actually capitalized correctly.
}
}% End of 'do this right before begin document' hook.
%%
%%%%%%%% The following is from preamble.dtx
%%
\def\input@path{{./}{../}{../../}{../../../}}    % Mmm, do we need to reset it to the previous value ?
\providecommand{\xmDefaultPreamble}{xmPreamble.tex}
\ifxmLoadPreamble
    \IfFileExists{\xmDefaultPreamble}
    {
        \typeout{Loading Ximera defaultPreamble \xmDefaultPreamble}
        \input{\xmDefaultPreamble}\makeatletter
    }{
        \typeout{Info: No default preamble loaded (\xmDefaultPreamble)}
    }
\fi
\providecommand{\xmDefaultPrintstyle}{xmPrintstyle.sty}
\ifonline\else\ifxmLoadPrintstyle   % only in PDF
    \IfFileExists{\xmDefaultPrintstyle}
    {
        \typeout{Loading Ximera defaultPrintstyle \xmDefaultPrintstyle}
        \input{\xmDefaultPrintstyle}\makeatletter
    }{
        \typeout{Info: No default printstyle loaded (\xmDefaultPrintstyle)}
    }
\fi\fi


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
%% End of file `ximera.cls'.
