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
%% src/interactives/hallmos.dtx  (with options: `classXimera')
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
%% src/interactives/sagemath.dtx  (with options: `classXimera')
%% src/jax.dtx  (with options: `classXimera')
%% src/ungraded.dtx  (with options: `classXimera')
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

%%
%%%%%%%% The following is from banner.dtx
%%
% Print the Ximera banner without redefining existing LaTeX commands.
\newcommand{\xmPrintBanner}{%
  \message{^^J}%
  \message{'::.}\message{ }\message{.::'}\message{::}\message{}\message{:::::}\message{ }\message{ }\message{:::::}\message{}\message{.:::::::::::::::::::.}\message{ }\message{}\message{:::}\message{^^J}%
  \message{ }\message{'::.::'}\message{ }\message{::}\message{:::}\message{:::}\message{ }\message{:::}\message{:::}\message{::}\message{}\message{ }\message{ }\message{ }\message{ }\message{ }\message{ }\message{ }\message{:::}\message{ }\message{::'::}\message{^^J}%
  \message{ }\message{ }\message{:::}\message{ }\message{ }\message{::}\message{:::}\message{}\message{:::}\message{:::}\message{}\message{:::}\message{ :::::::::}\message{.::::::::'}\message{}\message{::'}\message{'::}\message{^^J}%
  \message{ }\message{.::'::.}\message{ }\message{::}\message{:::}\message{}\message{:::}\message{:::}\message{}\message{:::}\message{::}\message{ }\message{ }\message{ }\message{ }\message{::}\message{}\message{'::.}\message{ }\message{::'}\message{ }\message{'::}\message{^^J}%
  \message{.::'}\message{ }\message{'::.}\message{::}\message{:::}\message{ }\message{':::'}\message{ }\message{:::}\message{':::::::::}\message{::}\message{ }\message{}\message{'::.::'}\message{ }\message{ }\message{'::}\message{^^J}%
  \message{^^J}%
}
\xmPrintBanner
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
\newif\ifxmFoldableDefaultOpen% Default initial disclosure state.
\xmFoldableDefaultOpentrue% Default: true.
\newif\ifxm@foldableOpen% Current foldable initial state.
\xm@foldableOpenfalse% Default: false.
\newif\ifxm@foldableTitleSeen% Tracks a supplied foldable title.
\xm@foldableTitleSeenfalse% Default: false.
\newif\ifxm@foldableInitialSeen% Tracks a supplied initial-state key.
\xm@foldableInitialSeenfalse% Default: false.
\newif\ifxm@foldableTitleBlank% Tracks a blank foldable title.
\xm@foldableTitleBlankfalse% Default: false.
\newif\ifxmLoadCSS% Load the automatic online CSS file if present.
\xmLoadCSStrue% Default: load CSS.
\newif\ifxmFreeResponseDefaultGiven% Default given status for free responses.
\xmFreeResponseDefaultGiventrue% Default: true.
\newif\ifxm@freeResponseGiven% Current free response given state.
\xm@freeResponseGivenfalse% Default: false.
\newif\ifxmUsePopoverFootnotes% Experimental online overlay footnotes.
\xmUsePopoverFootnotesfalse% Default: preserve inline footnotes.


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
\DeclareOption{nodefaultcss}{\xmLoadCSSfalse}
\DeclareOption{nooutcomes}{\xmShowLearningOutcomesfalse}% Hide learning outcome lists in PDF.
% Explicit visibility overrides the preset. Hide wins conflicting options.
\DeclareOption{instructornotes}{\let\xm@instructorNotesOverride\xmShowInstructorNotestrue}
\DeclareOption{instructornotes=show}{\let\xm@instructorNotesOverride\xmShowInstructorNotestrue}
\DeclareOption{instructornotes=hide}{\let\xm@instructorNotesOverride\xmShowInstructorNotesfalse}
\DeclareOption{noinstructornotes}{\let\xm@instructorNotesOverride\xmShowInstructorNotesfalse}% Legacy spelling for hide.
\DeclareOption{hints}{\xmShowHintstrue}% Show hints.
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
\RequirePackage{kvsetkeys}% Canonical foldable option parser.

\RequirePackage{currfile}
\RequirePackage{comment}
\RequirePackage{gettitlestring}
\RequirePackage{nameref}
\RequirePackage{epstopdf}
%%
%%%%%%%% The following is from hyperref.dtx
%%
% Page-label configuration is load-time only; preserve the explicit PDF option.
\ifonline\else
   \PassOptionsToPackage{pdfpagelabels}{hyperref}
\fi
\RequirePackage{hyperref}
\ifonline\else
   \hypersetup{colorlinks=true,allcolors=blue!30!black}
   \pdfstringdefDisableCommands{\def\hskip{}}% Quiet PDF-string warnings.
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
%%
%%%%%%%% The following is from makeCounter.dtx
%%
% Create a counter if necessary, then reset it.
\newcommand{\MakeCounter}[1]{%
   \@ifundefined{c@#1}{\newcounter{#1}}{}%
   \setcounter{#1}{0}%
}

%%
%%%%%%%% The following is from pagesetup.dtx
%%
%% Preserve the historical Ximera layout as the built-in default.
%  Apply these hooks once, before loading the shared preamble and printstyle,
%  so normal LaTeX length assignments in either file can override the defaults.
%  Authors may also predefine either hook before \documentclass.
\providecommand{\xmDefaultPageLayout}{% Default: 62pt margins, 345pt text width, 14pt head height.
   \setlength{\oddsidemargin}{62pt}%
   \setlength{\evensidemargin}{62pt}%
   \setlength{\textwidth}{345pt}%
   \setlength{\headheight}{14pt}%
}
\providecommand{\xmDefaultParagraphLayout}{% Default: no indentation, 5pt paragraph skip.
   \setlength{\parindent}{0pt}%
   \setlength{\parskip}{5pt}%
}
\xmDefaultPageLayout
\xmDefaultParagraphLayout


%%
%%%%%%%% The following is from metadata.dtx
%%
% Metadata declarations do not produce typeset output.
\newcommand{\license}[1]{}
\newcommand{\acknowledgement}[1]{}

% Taxonomy metadata; leave amsmath's equation \tag unchanged.
\newcommand{\xmTag}[1]{}




%%
%%%%%%%% The following is from macros.dtx
%%
% Inline math presentation; leave standard operators and nested styles intact.
\newcommand{\xmInlineMathStyle}{\displaystyle}% Default: display style for inline math.
\everymath{\xmInlineMathStyle}

%%
%%%%%%%% The following is from theorems.dtx
%%
%% Preserve amsthm's definition-style semantics, including numbered and
%% unnumbered environments, optional notes, references and list handling.
%% Only the PDF style is changed; the HTML adapter retains definition style.
% All theorem hooks receive the environment role; number/title hooks also
% receive the corresponding number or optional title.
\newcommand{\xmBeforeTheoremStyle}[1]{}% Style hook for before theorem-like environments (including definitions) layout.
% Style hook for theorem-like heading numbers (role, native number, counter name).
\newcommand{\xmTheoremNumberStyle}[3]{\textup{#2}}% role, native number, counter name
\newcommand{\xmTheoremTitleStyle}[2]{{\fontseries\mddefault\upshape(#2)}}% Style hook for optional theorem-like titles.
\newcommand{\xmTheoremBodyBegin}[1]{\normalfont}% Style hook for at the start of theorem-like environments (including definitions) body content.
\newcommand{\xmTheoremBodyEnd}[1]{}% Style hook for at the end of theorem-like environments (including definitions) body content.
\newcommand{\xmAfterTheoremStyle}[1]{}% Style hook for after theorem-like environments (including definitions) layout.
% Retain the historical definition-style spacing and punctuation; the
% individual heading/body hooks control the content and typeface.
%% Use the native theorem template registry if it is active.  In particular,
%% tagging can replace amsthm's private macros even though amsthm is loaded.
\newif\ifxm@nativeTheoremTemplates
\ifdefined\IfInstanceExistsTF
   \IfInstanceExistsTF{thmstyle}{definition}{\xm@nativeTheoremTemplatestrue}{}
\fi
\ifxm@nativeTheoremTemplates
   \ifonline\else
      \DeclareInstanceCopy{thmstyle}{xmdefinition}{definition}
      %% The block implementation supplies its actual counter to the heading.
      %% The counter token list is the only private modern integration point.
      \ExplSyntaxOn
      \cs_new:Npn \xmNativeTheoremCounter { \l__block_counter_tl }
      \ExplSyntaxOff
      \EditInstance{thmstyle}{xmdefinition}{
         caption-decls={\normalfont\bfseries},
         number-format={\xmTheoremNumberStyle{\@currenvir}{#1}{\xmNativeTheoremCounter}},
         note-format={\xmTheoremTitleStyle{\@currenvir}{#1}},
         body-decls={}
      }
      %% Keep the native optional-argument parser and tagging machinery.
      %% final-code runs after native setup, not in its deferred paragraph code.
      \newcommand{\xm@connectNativeTheoremBoundary}[1]{%
         \AddToHook{env/#1/begin}{\xmBeforeTheoremStyle{#1}}%
         \AddToHook{env/#1/end}{\xmTheoremBodyEnd{#1}}%
         %% The after hook must remain inside the environment group.
         \expandafter\let\csname xm@native@end@#1\expandafter\endcsname
            \csname end#1\endcsname
         \expandafter\protected\expandafter\def\csname end#1\endcsname{%
            \csname xm@native@end@#1\endcsname
            \xmAfterTheoremStyle{#1}}%
      }
      \newcommand{\xm@connectNativeTheorem}[1]{%
         \EditInstance{blockenv}{#1}{final-code={\xmTheoremBodyBegin{\@currenvir}\ignorespaces}}%
         \xm@connectNativeTheoremBoundary{#1}%
         \xm@maybeConnectNativeStar{#1}%
      }
      %% Some prereleases also create a starred environment sharing the
      %% base block instance. Do not touch unrelated preexisting environments.
      \newcommand{\xm@connectNativeStarIfDefined}[1]{%
         \ifcsname end#1*\endcsname
            \xm@connectNativeTheoremBoundary{#1*}%
         \fi
      }
      \ExplSyntaxOn
      \cs_new_protected:Npn \xm@connectIfNativeStyle #1
        {
          \str_if_eq:eeTF { \InstanceValue{captionedtext}{#1}{style} } { xmdefinition }
            { \xm@connectNativeTheorem{#1} }
            {
              \str_if_eq:eeT { \InstanceValue{captionedtext}{#1}{style} } { xmdefinition-swap }
                { \xm@connectNativeTheorem{#1} }
            }
        }
      \ExplSyntaxOff
      %% Let LaTeX declare the theorem first, then configure only instances
      %% using our style. Forward the complete native declaration syntax.
      \NewCommandCopy\xm@nativeNewtheorem\newtheorem
      \newcommand{\xm@declareNativeTheorem}[5]{%
         \IfNoValueTF{#3}{%
            \IfNoValueTF{#5}{\xm@nativeNewtheorem#1{#2}{#4}}{\xm@nativeNewtheorem#1{#2}{#4}[#5]}%
         }{%
            \IfNoValueTF{#5}{\xm@nativeNewtheorem#1{#2}[#3]{#4}}{\xm@nativeNewtheorem#1{#2}[#3]{#4}[#5]}%
         }%
      }
      \RenewDocumentCommand\newtheorem{s m o m o}{%
         \ifcsname #2*\endcsname
            \let\xm@maybeConnectNativeStar\@gobble
         \else
            \let\xm@maybeConnectNativeStar\xm@connectNativeStarIfDefined
         \fi
         \IfBooleanTF{#1}{\xm@declareNativeTheorem{*}{#2}{#3}{#4}{#5}}{\xm@declareNativeTheorem{}{#2}{#3}{#4}{#5}}%
         \xm@connectIfNativeStyle{#2}%
      }
   \fi
\else
\def\th@xmdefinition{%
   \normalfont
   \thm@headfont{\bfseries}%
   \thm@headpunct{.}%
   \thm@headsep 5\p@ plus\p@ minus\p@\relax
   \thm@preskip\topsep\relax
   \thm@postskip\thm@preskip\relax
}
% Preserve amsthm's optional-argument parsing, counters, labels, deferred
% heading and list layout. Only the Ximera PDF theorem style runs the hooks.
\ifonline\else
   \let\xm@theoremRole\@empty
   \let\xm@amsthmStart\@thm
   \let\xm@amsthmHeading\@begintheorem
   \let\xm@amsthmEnd\@endtheorem
   \def\@thm#1#2#3{%
      \let\xm@theoremRole\@empty
      \in@{\th@xmdefinition}{#1}%
      \ifin@
         \edef\xm@theoremRole{\@currenvir}%
         \def\xm@theoremCounter{#2}%
         \xmBeforeTheoremStyle{\xm@theoremRole}%
      \fi
      \xm@amsthmStart{#1}{#2}{#3}%
   }
   \def\@begintheorem#1#2[#3]{%
      \ifx\xm@theoremRole\@empty
         \xm@amsthmHeading{#1}{#2}[#3]%
      \else
         % amsthm boxes the heading here; restore the native heading
         % definitions immediately so nested non-Ximera styles cannot inherit ours.
         \let\xm@savedThmHead\thmhead
         \let\xm@savedSwappedHead\swappedhead
         \def\thmhead##1##2##3{%
            \thmname{##1}\thmnumber{\@ifnotempty{##1}{ }\xmTheoremNumberStyle{\xm@theoremRole}{##2}{\xm@theoremCounter}}%
            \thmnote{ \xmTheoremTitleStyle{\xm@theoremRole}{##3}}%
         }%
         \def\swappedhead##1##2##3{%
            \thmnumber{\xmTheoremNumberStyle{\xm@theoremRole}{##2}{\xm@theoremCounter}}%
            \thmname{\@ifnotempty{##2}{~}##1}%
            \thmnote{ \xmTheoremTitleStyle{\xm@theoremRole}{##3}}%
         }%
         \xm@amsthmHeading{#1}{#2}[#3]%
         \let\thmhead\xm@savedThmHead
         \let\swappedhead\xm@savedSwappedHead
         \xmTheoremBodyBegin{\xm@theoremRole}%
      \fi
      \ignorespaces
   }
   \def\@endtheorem{%
      \ifx\xm@theoremRole\@empty\else
         \xmTheoremBodyEnd{\xm@theoremRole}%
      \fi
      \xm@amsthmEnd
      \ifx\xm@theoremRole\@empty\else
         \xmAfterTheoremStyle{\xm@theoremRole}%
      \fi
   }
\fi

\fi

\ifonline
   \theoremstyle{definition}%
\else
   \theoremstyle{xmdefinition}%
\fi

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
%%
%%%%%%%% The following is from proof.dtx
%%
\renewcommand{\qedsymbol}{$\blacksquare$}
\newcommand{\xmBeforeProofStyle}{}% Style hook for before proof layout.
\newcommand{\xmProofTitleStyle}[1]{\itshape \bfseries #1{}\hspace{2ex}}% Style hook for proof heading.
\newcommand{\xmProofBodyBegin}{}% Style hook for at the start of proof body content.
\newcommand{\xmProofBodyEnd}{}% Style hook for at the end of proof body content.
\newcommand{\xmAfterProofStyle}{}% Style hook for after proof layout.
\ifonline\else
   \renewenvironment{proof}[1][\proofname]{%
      \xmBeforeProofStyle%
      \begin{trivlist}\item[\hskip \labelsep \xmProofTitleStyle{#1}]%
      \xmProofBodyBegin%
   }{%
      \qed\xmProofBodyEnd%
      \end{trivlist}\xmAfterProofStyle%
   }
\fi
%%
%%%%%%%% The following is from only.dtx
%%
\newcommand{\xmBeforePromptStyle}{}% Style hook for before visible styled prompt layout.
\newcommand{\xmPromptBodyBegin}{\color{gray!50!black}}% Default: dark gray prompt text.
\newcommand{\xmPromptBodyEnd}{}% Style hook for at the end of visible styled prompt body content.
\newcommand{\xmAfterPromptStyle}{}% Style hook for after visible styled prompt layout.
% HTML prompts are transparent; the PDF renderer uses the ordinary feature switches.
\ifonline
   \newenvironment{prompt}{}{}
\else
   \newcommand{\xm@promptStyledBegin}{\xmBeforePromptStyle\bgroup\xmPromptBodyBegin}
   \newcommand{\xm@promptStyledEnd}{\xmPromptBodyEnd\egroup\xmAfterPromptStyle}
   \newcommand{\xm@promptHiddenBegin}{\Collect@Body\@gobble}
   \newenvironment{prompt}{%
      \ifxmShowPrompts
         \ifxmStylePrompts
            \let\xm@promptBegin\xm@promptStyledBegin
            \let\xm@promptEnd\xm@promptStyledEnd
         \else
            \let\xm@promptBegin\bgroup
            \let\xm@promptEnd\egroup
         \fi
      \else
         \let\xm@promptBegin\xm@promptHiddenBegin
         \let\xm@promptEnd\ignorespacesafterend
      \fi
      \xm@promptBegin
   }{\xm@promptEnd}
\fi
\newcommand{\xmHtmlOnlyBodyFormat}{\color{red!50!black}}% Style hook for HTML-only content in diagnostic PDFs.
\ifonline
   \newenvironment{onlyPdf}{\setbox0\vbox\bgroup}{\egroup}
   \newenvironment{onlyHtml}{\bgroup}{\egroup}
   \newenvironment{onlineOnly}{\bgroup}{\egroup}
\else
   \newenvironment{onlyPdf}{\bgroup}{\egroup}
   \ifdefined\xmPrintHtmlOnlyAlsoInPdf
      \xmShowHtmlOnlyInPdftrue
   \fi
   % Finish branch selection before opening the group or hidden box.
   \newcommand{\xm@htmlOnlyEnvBegin}{%
      \ifxmShowHtmlOnlyInPdf
         \expandafter\@firstoftwo
      \else
         \expandafter\@secondoftwo
      \fi
      {\bgroup\xmHtmlOnlyBodyFormat}%
      {\setbox0\vbox\bgroup}%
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
      {\bgroup\xmHtmlOnlyBodyFormat#1\egroup}%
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
\newcommand{\xmBeforeProblemStyle}{}% Style hook for before problem-like environments layout.
% Default label spacing reproduces the old counter renderer's three spaces
% before the number (four when a depth counter is first created) and one
% trailing space, including the single separator in the heading itself.
% Keep this presentation out of the read-only number and counter commands.
\newcommand{\xmProblemNumberStyle}{\space\space\xm@problemNumberFirstDepthSpace\xmReadProblemNumber\space}% Style hook for displayed hierarchical problem number.
\newcommand{\xmProblemBodyBegin}{\slshape}% Style hook for at the start of problem-like environments body content.
\newcommand{\xmProblemBodyEnd}{}% Style hook for at the end of problem-like environments body content.
\newcommand{\xmAfterProblemStyle}{}% Style hook for after problem-like environments layout.
\MakeCounter{problem}
% Create the current depth counter if needed, without typesetting anything.
\def\xm@ensureProblemDepthCounter{%
   \ifcsname c@depth\Roman{problem@Depth}Count\endcsname
   \else
      \newcounter{depth\Roman{problem@Depth}Count}%
   \fi
}
\def\xm@leaveProblemDepth{%
   \edef\xm@childDepthCounter{depth\@Roman{\numexpr\value{problem@Depth}+1\relax}Count}%
   \ifcsname c@\xm@childDepthCounter\endcsname
      \ifnum\value{\xm@childDepthCounter}>0\relax
         \setcounter{\xm@childDepthCounter}{0}%
      \fi
   \fi
   \addtocounter{problem@Depth}{-1}%
}
% Select the displayed counter format at a particular nesting depth.
% Unconfigured depths use decimal numbers. Formats take a counter name.
\newcommand{\xmSetProblemNumberFormat}[2]{%
   \expandafter\def\csname xm@problemNumberFormat@\number\numexpr#1\relax\endcsname{#2}%
}
% Read the current number without advancing any counters.
\newcommand{\xmReadProblemNumber}{\xm@readProblemNumberAtDepth{1}}
\def\xm@readProblemNumberAtDepth#1{%
   \ifcsname xm@problemNumberFormat@#1\endcsname
      \csname xm@problemNumberFormat@#1\endcsname{depth\@Roman{#1}Count}%
   \else
      \arabic{depth\@Roman{#1}Count}%
   \fi
   \ifnum#1<\c@problem@Depth
      .\expandafter\xm@readProblemNumberAtDepth\expandafter{\number\numexpr#1+1\relax}%
   \fi
}

%%%%%% Configure various problem environment commands
\MakeCounter{problem@Depth}

%%%% Configure environments start content
\newcommand{\problemEnvironmentStart}[2]{%
   \stepcounter{problem@Depth}%
   % The first label at a new depth historically had one additional space.
   \ifcsname c@depth\Roman{problem@Depth}Count\endcsname
      \let\xm@problemNumberFirstDepthSpace\@empty
   \else
      \let\xm@problemNumberFirstDepthSpace\space
   \fi
   \xm@ensureProblemDepthCounter
   \stepcounter{depth\Roman{problem@Depth}Count}%
   \xmBeforeProblemStyle%
   \begin{trivlist}%
   \item[\hskip\labelsep\sffamily\bfseries\GetTranslation{#2} \xmProblemNumberStyle]%
   \xmProblemBodyBegin
}
%%%%% Configure environments end content %%%%%%
\newcommand{\problemEnvironmentEnd}{%
   \xmProblemBodyEnd%
   \xm@leaveProblemDepth
   \end{trivlist}%
   \xmAfterProblemStyle%
   \ifxmBreakAfterProblem
      \newpage
   \fi
}
%% Add a simple command that handles all the problem creation aspects:
\newcommand{\createProblemEnv}[2]{% This is a nice command to define a new problem-like environment for a content-author.
   % Historical optional spacing argument is accepted but has no layout effect.
   \newenvironment{#1}[1][]%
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
\newcommand{\xmBeforeHintStyle}{}% Style hook for before visible hint layout.
% The current PDF hint heading has no numeric component.
\newcommand{\xmHintNumberStyle}[1]{\small\slshape\bfseries #1:\hspace{2ex}}% Style hook for translated hint heading (currently unnumbered).
\newcommand{\xmHintBodyBegin}{\small\slshape}% Style hook for at the start of visible hint body content.
\newcommand{\xmHintBodyEnd}{}% Style hook for at the end of visible hint body content.
\newcommand{\xmAfterHintStyle}{}% Style hook for after visible hint layout.
% Visible auxiliary text blocks share a layout, but not styling or visibility.
% The enclosing environment group owns its end action, even when nested.
\newcommand{\xm@visibleAuxBlock}[5]{%
   \def\xm@auxEnd{#4\end{trivlist}#5}%
   #1%
   \begin{trivlist}%
   #2%
   #3%
}
\newcommand{\xm@hiddenAuxBlock}[1]{%
   \def\xm@auxEnd{\egroup#1}%
   \setbox0\vbox\bgroup
}

\newenvironment{hint}{%
   \ifxmShowHints
      \xm@visibleAuxBlock{\xmBeforeHintStyle}%
         {\item[\hskip \labelsep\xmHintNumberStyle{\GetTranslation{Hint}}]}%
         {\xmHintBodyBegin}{\xmHintBodyEnd}{\xmAfterHintStyle}%
   \else
      \xm@hiddenAuxBlock{\ignorespacesafterend}%
   \fi
}{\xm@auxEnd}

%%
%%%%%%%% The following is from abstract.dtx
%%
% Abstracts are optional. Ignore whitespace and empty paragraphs when
% deciding whether to render one; retain the actual body of nonempty abstracts.
\let\theabstract\@empty
\ExplSyntaxOn
\cs_new_protected:Npn \xm@abstractIfBlankTF #1
{
   \group_begin:
      \tl_set:Nn \l_tmpa_tl {#1}
      \tl_remove_all:Nn \l_tmpa_tl {\par}
      \tl_if_blank:VTF \l_tmpa_tl
         { \group_end: \use_i:nn }
         { \group_end: \use_ii:nn }
}
\ExplSyntaxOff
% Store the body for the PDF title renderer, even after the abstract
% environment's own group closes. Xourse resets/restores it per inclusion.
\RenewDocumentEnvironment{abstract}{+b}{%
   \xm@abstractIfBlankTF{#1}
      {\global\let\theabstract\@empty}
      {\protected@xdef\theabstract{#1}}%
}{}
%%
%%%%%%%% The following is from title.dtx
%%
\newcommand{\xmAuthorTextStyle}{}% Style hook for author text within its local rendering group.
\newcommand{\xmAuthorAttributionFormat}[1]{Author(s):~#1}% Style hook for printed author attribution including its label.
\newcommand{\xmRunningTitleFormat}[3]{\textsl{#1#2#3}}% Style hook for running page header title.
\newcommand{\xmRunningPageFormat}[1]{#1}% Style hook for running page number.
%% Define book-specific presentation hooks before the shared preamble and
%% automatic printstyle are loaded. Xourse owns the semantic operations.
% Style hook for collection cover page.
\def\xmBookTitleFormat#1#2#3{%
   \begin{center}
      ~\\ %puts space at top of page to move title down.
      \vskip .25\textheight
      \hrulefill\\
      \vskip 1em
      \bfseries{\Huge #1} \\
      \hrulefill\\
      \vskip 3em
      {\Large #2}
      \vskip 2em
      {\large #3}
   \end{center}
}
%% Called only when the feature requests continuous activity layout.
% Style hook for spacing between activities in continuous layout.
\def\xmBetweenActivities{\par\vspace{\topsep}}
% Style hook for printed practice file path.
\def\xmPracticePathFormat#1{\texttt{\detokenize{#1}}}
%% Title renderers accept metadata and a number, not counter/ToC operations.
\newcommand{\xmActivityPretitleFormat}[1]{{\flushleft\large\bfseries #1\par\vspace{-1em}}}% Style hook for activity pretitle.
\newcommand{\xmActivityTitleFormat}[3]{{\flushleft\LARGE\bfseries {#1}{#2}#3 \par }}% Style hook for activity title.

\newcommand{\xmChapterPretitleFormat}[1]{{\flushleft\small\sffamily\bfseries#1\par\vspace{-1.5em}}}% Style hook for chapter pretitle.
\newcommand{\xmChapterTitleFormat}[2]{{\flushleft\LARGE\sffamily\bfseries#1\hspace{1em}#2 \par }}% Style hook for chapter title.
\newcommand{\xmSectionPretitleFormat}[1]{{\flushleft\small\sffamily\bfseries#1\par\vspace{-1.5em}}}% Style hook for section pretitle.
\newcommand{\xmSectionTitleFormat}[2]{{\flushleft\Large\sffamily\bfseries#1\hspace{1em}#2 \par}}% Style hook for section title.
\newcommand{\xmTitleAbstractFormat}[1]{\vskip .6em\noindent\textit{#1}}% Style hook for printed title abstract.
\newcommand{\xmAfterTitleAbstract}{\par\vspace{2em}}% Style hook for spacing after the title abstract.
\newcommand{\xmActivityToCFormat}[2]{\if\relax\detokenize{#1}\relax#2\else#1~#2\fi}% Style hook for activity table-of-contents entry.
\newcommand{\xmChapterToCFormat}[2]{\textbf{#1\hspace{1em}#2}}% Style hook for chapter table-of-contents entry.
\newcommand{\xmSectionToCFormat}[2]{#1\hspace{1em}#2}% Style hook for section table-of-contents entry.

\newcommand{\xmPracticeTitleFormat}[4]{#4}% Style hook for practice title rendering.
\newcommand{\xmSectionRoleHeadingStyle}{\normalfont\large\bfseries}% Style hook for internal section headings under the legacy section role.
\newcommand{\xmSectionRoleSubheadingStyle}{\normalfont\normalsize\bfseries}% Style hook for internal subsection headings under the legacy section role.
% Author metadata defaults to empty. Xourse inherits it through grouped inclusion.
\let\@author\@empty
\def\author#1{\gdef\@author{#1}}

% Format only the printed author text, not the surrounding label or title.
\newcommand{\xmRenderAuthorText}[1]{%
   \begingroup
      % LaTeX's standard \and opens a new author tabular; here it is plain text.
      \def\and{and }%
      \xmAuthorTextStyle
      #1%
   \endgroup
}
\newcommand{\xm@printAuthorAttribution}{%
   \pdfOnly{%
      \ifxmShowAuthorAttribution
         \ifx\@author\@empty\else
            \insert\footins{%
               \reset@font\footnotesize
               \interlinepenalty\interfootnotelinepenalty
               \splittopskip\footnotesep
               \splitmaxdepth\dp\strutbox\floatingpenalty\@MM
               \hsize\columnwidth\@parboxrestore
               \color@begingroup
                  \noindent\rule\z@\footnotesep\xmAuthorAttributionFormat{\xmRenderAuthorText{\@author}}%
                  \@finalstrut\strutbox\par
               \color@endgroup
            }%
         \fi
      \fi
   }%
}

\let\title\relax
\newcommand{\title}[1][]{{\protected@xdef\@pretitle{#1}}\protected@xdef\@title}

\title{}

\newcounter{titlenumber}
\renewcommand{\thetitlenumber}{\arabic{titlenumber}}
\setcounter{titlenumber}{0}

%% Page marks are evaluated at shipout, retaining the legacy numbering flag.
\def\xm@runningTitle{%
   \ifxmShowActivityNumbers
      \xmRunningTitleFormat{\thetitlenumber}{\hspace{1em}}{\@title}%
   \else
      \xmRunningTitleFormat{}{}{\@title}%
   \fi
}
\newpagestyle{main}{
   \sethead[\xm@runningTitle][][] % even
      {}{}{\xm@runningTitle} % odd
   \setfoot[\xmRunningPageFormat{\thepage}][][] % even
      {}{}{\xmRunningPageFormat{\thepage}} % odd
}
\pagestyle{main}
% Default title renderer; xourse locally selects practice rendering when needed.
\def\xm@renderRoleTitle#1#2#3#4{#4}

\def\xm@processActivityTitle{%
   \addtocounter{titlenumber}{1}%
   \xmActivityPretitleFormat{\@pretitle}\space
   \ifxmShowActivityNumbers
      \xm@renderRoleTitle{activity}{\thetitlenumber}{\@title}{\xmActivityTitleFormat{\thetitlenumber}{\hspace{1em}}{\@title}}%
      \space\phantomsection
      \addcontentsline{toc}{section}{\xmActivityToCFormat{\thetitlenumber}{\@title}}%
   \else
      \xm@renderRoleTitle{activity}{}{\@title}{\xmActivityTitleFormat{}{\hspace{0em}}{\@title}}%
      \space\phantomsection
      \addcontentsline{toc}{section}{\xmActivityToCFormat{}{\@title}}%
   \fi
   \ifx\theabstract\@empty\else
      {\xmTitleAbstractFormat{\theabstract}\par}%
   \fi
   \setcounter{problem}{0}\setcounter{section}{0}\setcounter{subsection}{0}%
   \ifx\theabstract\@empty\else\xmAfterTitleAbstract\fi
   \xm@printAuthorAttribution
}
\def\xm@processChapterTitle{%
   \addtocounter{titlenumber}{1}%
   \xmChapterPretitleFormat{\@pretitle}%
   \xm@renderRoleTitle{chapter}{\thetitlenumber}{\@title}{\xmChapterTitleFormat{\thetitlenumber}{\@title}}%
   \phantomsection\addcontentsline{toc}{section}{\xmChapterToCFormat{\thetitlenumber}{\@title}}%
   \ifx\theabstract\@empty\else
      {\xmTitleAbstractFormat{\theabstract}\par}%
   \fi
   \setcounter{problem}{0}\setcounter{section}{0}%
   \ifx\theabstract\@empty\else\xmAfterTitleAbstract\fi
}
%% Named heading implementations, installed at the historical section-title boundary.
\def\xm@sectionRoleSection{\@startsection{subsection}{2}{\z@}%
      {-3.25ex\@plus -1ex \@minus -.2ex}%
      {1.5ex \@plus .2ex}%
      {\xmSectionRoleHeadingStyle}}
\def\xm@sectionRoleSubsection{\@startsection{subsubsection}{3}{\z@}%
      {-3.25ex\@plus -1ex \@minus -.2ex}%
      {1.5ex \@plus .2ex}%
      {\xmSectionRoleSubheadingStyle}}
\def\xm@processSectionTitle{%
   \addtocounter{section}{1}
   \setcounter{sectiontitlenumber}{\value{section}}
   \xmSectionPretitleFormat{\@pretitle}%
   \xm@renderRoleTitle{section}{\thetitlenumber.\thesectiontitlenumber}{\@title}{\xmSectionTitleFormat{\thetitlenumber.\thesectiontitlenumber}{\@title}}%
   \phantomsection\addcontentsline{toc}{section}{\xmSectionToCFormat{\thetitlenumber.\thesectiontitlenumber}{\@title}}%
   \ifx\theabstract\@empty\else
      {\xmTitleAbstractFormat{\theabstract}\par}%
   \fi
   \setcounter{subsection}{0}%
   \ifx\theabstract\@empty\else\xmAfterTitleAbstract\fi
   \let\section\xm@sectionRoleSection
   \let\subsection\xm@sectionRoleSubsection
}
%% The public command dispatches to the selected role. A role selection also
%% restores the dispatcher if an author or the book cover replaced maketitle,
%% as the legacy chapterstyle/sectionstyle commands did.
% Keep the selected processor late-bound so later preamble customizations apply.
\def\xm@titleProcessor{\xm@processActivityTitle}
\def\xm@dispatchTitle{\xm@titleProcessor}
\let\maketitle\xm@dispatchTitle

\def\xm@selectTitleProcessor#1{%
   \def\xm@titleProcessor{#1}%
   \let\maketitle\xm@dispatchTitle
}

% The switch changes the numbering scheme, not heading visibility.
\let\xm@baseThesection\thesection
\let\xm@baseThesubsection\thesubsection
\renewcommand{\thesection}{\ifxmUseActivitySectionNumbers\arabic{titlenumber}.\arabic{section}\else\xm@baseThesection\fi}
\renewcommand{\thesubsection}{\ifxmUseActivitySectionNumbers\arabic{titlenumber}.\arabic{section}.\arabic{subsection}\else\xm@baseThesubsection\fi}

\def\activitystyle{}
\newcounter{sectiontitlenumber}
% Default presentation depths; printstyle can override these native counters.
\setcounter{secnumdepth}{2}
\setcounter{tocdepth}{2}
\newcommand\chapterstyle{%
   \def\activitystyle{activity-chapter}
   \xm@selectTitleProcessor\xm@processChapterTitle
}
\newcommand\sectionstyle{%
   \def\activitystyle{activity-section}
   \xm@selectTitleProcessor\xm@processSectionTitle
}

% xourse.4ht consumes these role strings when emitting activity cards.
\ifxm@useOnlinePresentationPreset
   \renewcommand\chapterstyle{\def\activitystyle{chapter}}
   \renewcommand\sectionstyle{\def\activitystyle{section}}
\fi
%%
%%%%%%%% The following is from image.dtx
%%
\providecommand{\xmDefaultGraphicsPath}{/xmPictures}
\newcommand{\xmDefaultImageWidth}{3in}% Style hook for default image width.
\newcommand{\xmImageFormat}[2]{\begin{center}\resizebox{#1}{!}{#2}\end{center}}% Style hook for printed image layout.
\newcommand{\xmPrintedAltTextFormat}[1]{{\footnotesize\color{gray}Alt text: #1}}% Style hook for printed image alternative text.
\graphicspath{  %% When looking for images,
   {./}            %% look here first,
   {.\xmDefaultGraphicsPath/}   %% then look for a pictures folder,
   {..\xmDefaultGraphicsPath/}   %% then look for a pictures folder,
   {../..\xmDefaultGraphicsPath/}   %% then look for a pictures folder,
   {../../..\xmDefaultGraphicsPath/}   %% then look for a pictures folder,
}
\NewDocumentEnvironment{image}{O{\xmDefaultImageWidth} +b}{%
   \xmImageFormat{#1}{#2}%
}{}
\newcommand{\alt}[1]{}       %% Deprecated

\providecommand\xmaltprint{}
%% use \undef\xmaltprint to NOT have \xmalt output in the PDF
% ximera.4ht replaces this PDF alt-text presentation for HTML.
\newcommand{\xmalt}[1]{%
   \ifxmShowPrintedAltText
      \ifdefined\xmaltprint%
         \xmPrintedAltTextFormat{#1}%
      \fi%
   \fi%
}


%%
%%%%%%%% The following is from interactives/javascript.dtx
%%
\newcommand{\xmJavaScriptListingOptions}{numbers=left,frame=lines,label=JavaScript,labelposition=topline}% Style hook for JavaScript listings.
\newcommand{\xmInlineJavaScriptFormat}[1]{\mbox{\texttt{\detokenize{#1}}}}% Style hook for printed inline JavaScript.
%% A FancyVerb key expands the public per-environment key list at entry.
%% Keep the native scanner, starred variant and optional user keys intact.
\define@key{FV}{xmListingOptions}{%
   \expandafter\let\expandafter\xm@listingOptions\csname xm#1ListingOptions\endcsname
   \expandafter\fvset\expandafter{\xm@listingOptions}%
}
\ifonline
   \DefineVerbatimEnvironment{javascript}{Verbatim}{numbers=left,frame=lines,label=JavaScript,labelposition=topline}
\else
   \DefineVerbatimEnvironment{javascript}{Verbatim}{xmListingOptions=JavaScript}
\fi

\def\js#1{\xmInlineJavaScriptFormat{#1}}





%%
%%%%%%%% The following is from interactives/include.dtx
%%
\newcommand{\xmResourceLinkFormat}[3]{#3}% Style hook for printed interactive resource links.
\newcommand{\xmInteractiveFormat}[2]{Interactive}% Style hook for printed generic interactive representation.
\define@key{interactive}{id}{\def\interactive@id{#1}}
\setkeys{interactive}{id=}

\newcommand{\includeinteractive}[2][]{
   \setkeys*{interactive}{#1}%
   \ifthenelse{\equal{\interactive@id}{}}{}{\recordvariable{\interactive@id}}
   \xmInteractiveFormat{#1}{#2}
}

%%
%%%%%%%% The following is from interactives/geogebra.dtx
%%
\newcommand{\xmGeoGebraFormat}[3]{\xmResourceLinkFormat{geogebra}{https://www.geogebra.org/m/#1}{GeoGebra link: \url{https://www.geogebra.org/m/#1}}}% Style hook for printed GeoGebra representation.
\newcommand{\geogebra}[3]{\xmGeoGebraFormat{#1}{#2}{#3}}
%%
%%%%%%%% The following is from interactives/doenet.dtx
%%
\newcommand{\xmDoenetFormat}[3]{\xmResourceLinkFormat{doenet}{https://beta.doenet.org/activityViewer/#1}{Doenet link: \url{https://beta.doenet.org/activityViewer/#1}}}% Style hook for printed Doenet representation.
\newcommand{\doenet}[3]{\xmDoenetFormat{#1}{#2}{#3}}%
%%
%%%%%%%% The following is from interactives/desmos.dtx
%%
\newcommand{\xmDesmosFormat}[3]{\xmResourceLinkFormat{desmos}{https://www.desmos.com/calculator/#1}{Desmos link: \url{https://www.desmos.com/calculator/#1}}}% Style hook for printed Desmos representation.
\newcommand{\desmos}[3]{\xmDesmosFormat{#1}{#2}{#3}}
\newcommand{\xmDesmosThreeDFormat}[3]{\xmResourceLinkFormat{desmosThreeD}{https://www.desmos.com/3d/#1}{Desmos3D link: \url{https://www.desmos.com/3d/#1}}}% Style hook for printed Desmos 3D representation.
\newcommand{\desmosThreeD}[3]{\xmDesmosThreeDFormat{#1}{#2}{#3}}
% Style hook for printed Google Sheets representation.
%%
%%%%%%%% The following is from interactives/google.dtx
%%
\newcommand{\xmGoogleSheetFormat}[5]{%
   \xmResourceLinkFormat{googleSheet}{https://docs.google.com/spreadsheets/d/#1}{Google Spreadsheet link: \expandafter\url{\detokenize{https://docs.google.com/spreadsheets/d/#1}}}%
}
\newcommand{\googleSheet}[5]{\xmGoogleSheetFormat{#1}{#2}{#3}{#4}{#5}}


%%
%%%%%%%% The following is from interactives/graph.dtx
%%
\newcommand{\xmGraphFormat}[2]{\text{Graph of $#2$}}% Style hook for printed graph representation.
\newcommand{\graph}[2][]{\xmGraphFormat{#1}{#2}}


%%
%%%%%%%% The following is from interactives/hallmos.dtx
%%
\newcommand{\xmBeforeHallmosStyle}{}% Style hook before printed Hallmos content.
\newcommand{\xmHallmosBodyBegin}{\par\noindent}% Style hook at the start of printed Hallmos body content.
\newcommand{\xmHallmosBodyEnd}{\par}% Style hook at the end of printed Hallmos body content.
\newcommand{\xmAfterHallmosStyle}{}% Style hook after printed Hallmos content.
\newcommand{\xmHallmosFormat}[2]{\xmBeforeHallmosStyle\xmHallmosBodyBegin #2\xmHallmosBodyEnd\xmAfterHallmosStyle}% Style hook for printed Hallmos rendering.
\newcommand{\hallmos}[2][]{\xmHallmosFormat{#1}{#2}}
\newenvironment{hallmosEnv}[1][]{\xmBeforeHallmosStyle\xmHallmosBodyBegin}{\xmHallmosBodyEnd\xmAfterHallmosStyle}
%%
%%%%%%%% The following is from link.dtx
%%
\newcommand{\xmLinkFootnoteText}[2]{See #1 at \url{#2}}% Style hook for link footnote text.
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
      {\href{#3}{#2}\ifxmShowLinkFootnotes\ifdefined\xmLinkHasFootnote\footnote{\xmLinkFootnoteText{#2}{#3}}\fi\fi}%
}
%%
%%%%%%%% The following is from interactives/video.dtx
%%
\newcommand{\xmYouTubeFormat}[1]{\xmResourceLinkFormat{youtube}{https://www.youtube.com/watch?v=#1}{YouTube link: \url{https://www.youtube.com/watch?v=#1}}}% Style hook for printed YouTube representation.
\newcommand{\youtube}[1]{\xmYouTubeFormat{#1}}
%%
%%%%%%%% The following is from answer.dtx
%%
\newcommand{\answerFormatLength}{2cm}% Style hook for fixed answer-line width.
%% Presentation values; existing named answer renderers remain the public
%% selection interface. These are evaluated at each use.
\newcommand{\xmAnswerRuleThickness}{0.4pt}% Style hook for answer-line thickness.
\newcommand{\xmAnswerFlexibleScale}{2}% Style hook for flexible answer-box scale.
\newcommand{\xmAnswerColor}{blue}% Style hook for visible answer color.
\newcommand{\xmGivenAnswerAnnotation}{\scriptstyle\mathrm{given}}% Style hook for given-answer annotation.
\newcommand{\xmAnswerDots}{\ldots\ldots}% Style hook for dotted answer placeholder.

\newcommand{\answerFormatDots}[1]{\xmAnswerDots}% Style hook for dotted answer renderer.
\newcommand{\answerFormatLine}[1]{\protect\rule{\answerFormatLength}{\xmAnswerRuleThickness}}% Style hook for fixed-width answer-line renderer.
\newcommand{\answerFormatFlexibleLine}[1]{\protect\rule{\widthof{$#1$}*\xmAnswerFlexibleScale}{\xmAnswerRuleThickness}}% Style hook for content-width answer-line renderer.
\newcommand{\answerFormatFlexibleBox}[1]{\fbox{\scalebox{\xmAnswerFlexibleScale}{\phantom{$#1$}}}}% Style hook for content-width blank answer box.

\newcommand{\answerFormatPlain}[1]{\ensuremath{#1}}% Style hook for plain answer renderer.
\newcommand{\answerFormatBlue}[1]{\color{\xmAnswerColor}\ensuremath{#1}}% Style hook for colored answer renderer.
\newcommand{\answerFormatBoxed}[1]{\fbox{\ensuremath{#1}}}% Style hook for boxed answer renderer.
\newcommand{\answerFormatBoxedGiven}[1]{\underset{\xmGivenAnswerAnnotation}{\fbox{\ensuremath{#1}}}}% Style hook for boxed given-answer renderer.

\let\handoutAnswerFormat\answerFormatDots% Style hook for handout answer renderer selection.
\let\defaultAnswerFormat\answerFormatBlue% Style hook for default answer renderer selection.
\let\givenAnswerFormat\answerFormatBoxedGiven% Style hook for given-answer renderer selection.

\ifonline
   \newcommand{\recordvariable}[1]{}
\else
   \newwrite\idfile
   \immediate\openout\idfile=\jobname.ids
   \newcommand{\recordvariable}[1]{\ifthenelse{\equal{#1}{}}{}{\immediate\write\idfile{var #1;}}}
\fi
\define@key{answer}{given}[true]{\def\ans@given{#1}}
% Accept answer options used by the HTML backend without PDF-only assignments.
\define@key{answer}{tolerance}{\def\ans@tol{#1}}
\define@key{answer}{validator}{}

\define@key{answer}{id}{\def\ans@id{#1}}
\define@key{answer}{format}{}
% Online-only options remain valid in PDF; the HTML backend handles them.
\define@key{answer}{onlinenoinput}[false]{}
\define@key{answer}{onlineshowanswerbutton}[false]{}
\setkeys{answer}{id=,given=false}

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
      \GenericError{\space\space\space\space}% Throw an error if the answer isn't in mathmode.
         {Attempt to use \@backslashchar answer outside of math mode}
         {See https://github.com/ximeraProject/ximeraLatex for explanation.}
         {Need to use either inline or display math.}%
   \fi
}
%%
%%%%%%%% The following is from choice.dtx
%%
\newcommand{\xmCorrectChoiceMark}{\checkmark}% Style hook for correct-choice symbol.
\newcommand{\xmChoiceListMarkFormat}{\,\xmCorrectChoiceMark\,}% Style hook for correct-choice mark in lists.
\newcommand{\xmChoiceInlineMarkFormat}{\xmCorrectChoiceMark\ignorespaces}% Style hook for correct-choice mark inline.
\newcommand{\xmChoiceItemFormat}[1]{#1}% Style hook for choice item content.
\newcommand{\xmBeforeMultipleChoiceStyle}{}% Style hook for before multiple choice layout.
\newcommand{\xmMultipleChoiceBodyBegin}{}% Style hook for at the start of multiple choice body content.
\newcommand{\xmMultipleChoiceBodyEnd}{}% Style hook for at the end of multiple choice body content.
\newcommand{\xmAfterMultipleChoiceStyle}{}% Style hook for after multiple choice layout.
\newcommand{\xmBeforeSelectAllStyle}{}% Style hook for before select-all layout.
\newcommand{\xmSelectAllBodyBegin}{}% Style hook for at the start of select-all body content.
\newcommand{\xmSelectAllBodyEnd}{}% Style hook for at the end of select-all body content.
\newcommand{\xmAfterSelectAllStyle}{}% Style hook for after select-all layout.
\newcommand{\xmWordChoiceOpen}{(\hspace{-.25em} }% Style hook for opening word-choice delimiter.
\newcommand{\xmWordChoiceSeparator}{/ }% Style hook for separator between word choices.
\newcommand{\xmWordChoiceAfterItem}{\hspace{-.25em}\ignorespaces}% Style hook for spacing after a word-choice item.
\newcommand{\xmWordChoiceClose}{)}% Style hook for closing word-choice delimiter.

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
   \item{\xmChoiceItemFormat{#2}}
   \xm@finishChoice{\xmChoiceListMarkFormat}%
}

\newcommand{\choiceEXP}[2][]{%
   \expandafter\setkeys\expandafter{choice}{#1}%
   \item{\xmChoiceItemFormat{#2}}
   \xm@finishChoice{\xmChoiceListMarkFormat}%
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
      \xmWordChoiceOpen
      \firstinlinechoicefalse
   \else
      \xmWordChoiceSeparator
   \fi
   \xmChoiceItemFormat{#2}
   \xm@finishChoice{\xmChoiceInlineMarkFormat}%
   \xmWordChoiceAfterItem%
}

\newenvironment{multipleChoice}[1][]
{% Environment Start Code
   \setkeys{multipleChoice}{#1}%
   \recordvariable{\mc@id}%
   \xmBeforeMultipleChoiceStyle%
   \begin{trivlist}
   \item[\hskip \labelsep\small\bfseries \GetTranslation{Multiple Choice}:]\hfil
   \xmMultipleChoiceBodyBegin%
   \begin{enumerate}
}{%
   \end{enumerate}%
   \xmMultipleChoiceBodyEnd%
   \end{trivlist}%
   \xmAfterMultipleChoiceStyle%
}

\newenvironment{multipleChoice@}[1][]{}{\xmWordChoiceClose}

\ifonline
   \expandafter\@firstoftwo
\else
   \expandafter\@secondoftwo
\fi
{\let\xm@ifShowOnlyCorrectWordChoice\ifxmShowOnlyCorrectWordChoice}
{\def\xm@ifShowOnlyCorrectWordChoice{\ifxmShowOnlyCorrectWordChoice}}

\newcommand{\wordChoice}[1]{%
   \let\choicetemp\choice% Assign a "choicetemp" command to duplicate choice.
   \xm@ifShowOnlyCorrectWordChoice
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

\newenvironment{selectAll}[1][]{%
   \xmBeforeSelectAllStyle%
   \begin{trivlist}\item[\hskip \labelsep\small\bfseries \GetTranslation{Select All Correct Answers}:]\hfil
   \xmSelectAllBodyBegin%
   \begin{enumerate}%
}{%
   \end{enumerate}%
   \xmSelectAllBodyEnd%
   \end{trivlist}%
   \xmAfterSelectAllStyle%
}











%%
%%%%%%%% The following is from solution.dtx
%%
\newcommand{\xmBeforeSolutionStyle}{}% Style hook for before visible solution layout.
\newcommand{\xmSolutionBodyBegin}{}% Style hook for at the start of visible solution body content.
\newcommand{\xmSolutionBodyEnd}{}% Style hook for at the end of visible solution body content.
\newcommand{\xmAfterSolutionStyle}{}% Style hook for after visible solution layout.

\ifonline
   \expandafter\@firstoftwo
\else
   \expandafter\@secondoftwo
\fi
{\let\xm@ifShowSolutions\ifxmShowSolutions}
{\def\xm@ifShowSolutions{\ifxmShowSolutions}}
\newenvironment{solution}{%
   \xm@ifShowSolutions
      \ifonline
         \xm@visibleAuxBlock{}{\item[\hskip \labelsep\bfseries \GetTranslation{Solution}:\hspace{2ex}]}{}{}{}%
      \else
         \xm@visibleAuxBlock{\xmBeforeSolutionStyle}%
            {\item[\hskip \labelsep\bfseries \GetTranslation{Solution}:\hspace{2ex}]}%
            {\xmSolutionBodyBegin}{\xmSolutionBodyEnd}{\xmAfterSolutionStyle}%
      \fi
   \else
      \xm@hiddenAuxBlock{}%
   \fi
}{\xm@auxEnd}
%%
%%%%%%%% The following is from feedback.dtx
%%
\newcommand{\xmBeforeFeedbackStyle}{}% Style hook for before visible feedback layout.
\newcommand{\xmFeedbackTitleStyle}[1]{(\expandafter\texttt{#1}):\hspace{2ex}}% Style hook for displayed feedback condition.
\newcommand{\xmFeedbackBodyBegin}{\small\slshape}% Style hook for at the start of visible feedback body content.
\newcommand{\xmFeedbackBodyEnd}{}% Style hook for at the end of visible feedback body content.
\newcommand{\xmAfterFeedbackStyle}{}% Style hook for after visible feedback layout.

% Standalone grouped validator environment is unsupported pending repair of
% group validation and math-expressions loading. The answer validator key remains supported.
% % Style hook for printed validator text.
% \newcommand{\xmValidatorFormat}[1]{\mbox{\texttt{\detokenize\expandafter{#1}}}}
% \newenvironment{validator}[1][]{
%    \def\PH@Command{#1}% Use PH@Command to hold the content and be a target for "\expandafter" to expand once.
%    \xmValidatorFormat{\PH@Command}% Now expand PH@Command once and then detokenize.
% }{}
% Accept legacy group validators without executing their broken group code.
\newenvironment{validator}[1][]{%
   \ClassWarning{ximera}{Grouped validator environment is temporarily disabled pending repair.%
      \MessageBreak Group validation code ignored; individual answer validation remains available}%
}{}

\newenvironment{feedback}[1][attempt]{%
   \ifxmShowFeedback
      \edef\xm@feedbackCondition{\GetTranslation{#1}}%
      \xm@visibleAuxBlock{\xmBeforeFeedbackStyle}%
      {\item[\hskip \labelsep\small\slshape\bfseries \GetTranslation{Feedback}\xmFeedbackTitleStyle{\xm@feedbackCondition}]}%
      {\xmFeedbackBodyBegin}{\xmFeedbackBodyEnd}{\xmAfterFeedbackStyle}%
   \else
      \xm@hiddenAuxBlock{}%
   \fi
}{\xm@auxEnd}
%%
%%%%%%%% The following is from freeresponse.dtx
%%
\newcommand{\xmBeforeFreeResponseStyle}{}% Style hook for before visible free response layout.
\newcommand{\xmFreeResponseBodyBegin}{}% Style hook for at the start of visible free response body content.
\newcommand{\xmFreeResponseBodyEnd}{}% Style hook for at the end of visible free response body content.
\newcommand{\xmAfterFreeResponseStyle}{}% Style hook for after visible free response layout.

% Legacy ifthen Boolean retained for author compatibility.
\newboolean{given}
\setboolean{given}{true}

% Default given status is configurable; each response has its own local key state.
\define@key{freeResponse}{given}[true]{%
   \ifthenelse{\equal{#1}{true}}{\xm@freeResponseGiventrue}{%
      \ifthenelse{\equal{#1}{false}}{\xm@freeResponseGivenfalse}{%
         \PackageError{ximera}{Invalid freeResponse given value: #1}{Use given=true or given=false.}%
      }%
   }%
}
\define@key{freeResponse}{true}[]{\xm@freeResponseGiventrue}
\define@key{freeResponse}{false}[]{\xm@freeResponseGivenfalse}
\newcommand{\xm@freeResponseOptions}[1]{%
   \ifxmFreeResponseDefaultGiven
      \xm@freeResponseGiventrue
   \else
      \xm@freeResponseGivenfalse
   \fi
   \setkeys{freeResponse}{#1}%
}
\newenvironment{freeResponse}[1][]{%
   \xm@freeResponseOptions{#1}%
   \ifxm@freeResponseGiven
      \ifxmDecorateGivenFreeResponses
         \xm@visibleAuxBlock{\xmBeforeFreeResponseStyle}%
            {\item[\hskip \labelsep\bfseries \GetTranslation{Free Response (Given)}:\hspace{2ex}]}%
            {\xmFreeResponseBodyBegin}{\xmFreeResponseBodyEnd}{\xmAfterFreeResponseStyle}%
      \else
         \xm@visibleAuxBlock{\xmBeforeFreeResponseStyle}{\item}%
            {\xmFreeResponseBodyBegin}{\xmFreeResponseBodyEnd}{\xmAfterFreeResponseStyle}%
      \fi
   \else
      \ifxmShowFreeResponses
         \xm@visibleAuxBlock{\xmBeforeFreeResponseStyle}%
            {\item[\hskip \labelsep\bfseries \GetTranslation{Free Response}:\hspace{2ex}]}%
            {\xmFreeResponseBodyBegin}{\xmFreeResponseBodyEnd}{\xmAfterFreeResponseStyle}%
      \else
         \xm@hiddenAuxBlock{}%
      \fi
   \fi
}{\xm@auxEnd}
%%
%%%%%%%% The following is from verbatim.dtx
%%
\newcommand{\xmCodeListingOptions}{numbers=left,frame=lines,label=Code,labelposition=topline}% Style hook for code listings.
\newcommand{\xmPythonListingOptions}{numbers=left,frame=lines,label=Python,labelposition=topline}% Style hook for Python listings.
\newcommand{\xmJavaScriptCodeListingOptions}{numbers=left,frame=lines,label=JavaScript,labelposition=topline}% Style hook for JavaScript code listings.
\ifonline
   \DefineVerbatimEnvironment{code}{Verbatim}{numbers=left,frame=lines,label=Code,labelposition=topline}
\else
   \DefineVerbatimEnvironment{code}{Verbatim}{xmListingOptions=Code}
\fi
\ifonline
   \DefineVerbatimEnvironment{python}{Verbatim}{numbers=left,frame=lines,label=Python,labelposition=topline}
\else
   \DefineVerbatimEnvironment{python}{Verbatim}{xmListingOptions=Python}
\fi
\ifonline
   \DefineVerbatimEnvironment{javascriptCode}{Verbatim}{numbers=left,frame=lines,label=JavaScript,labelposition=topline}
\else
   \DefineVerbatimEnvironment{javascriptCode}{Verbatim}{xmListingOptions=JavaScriptCode}
\fi


%%% On the web, translate verbatim and lstlisting blocks into |<pre>|
%%% elements.
%%%    \begin{macrocode}
%%%<*cfgXimera>
%%\ConfigureEnv{verbatim}{\ifvmode\IgnorePar\fi\EndP\HCode{<pre style="white-space: pre; background-color: lightgray;" >}}{\ifvmode\IgnorePar\fi\EndP\HCode{</pre>}}{}{}
%%\ConfigureEnv{lstlisting}{\ifvmode\IgnorePar\fi\EndP\HCode{<pre>}}{\ifvmode\IgnorePar\fi\EndP\HCode{</pre>}}{}{}
%%%</cfgXimera>
%%%    \end{macrocode}
%%
%%%%%%%% The following is from dialogue.dtx
%%
\newcommand{\xmDialogueLabelFormat}[1]{\hspace{\labelsep}\textbf{#1:}}% Style hook for dialogue speaker labels.
\newcommand{\xmBeforeDialogueStyle}{}% Style hook for before dialogue layout.
\newcommand{\xmDialogueBodyBegin}{}% Style hook for at the start of dialogue body content.
\newcommand{\xmDialogueBodyEnd}{}% Style hook for at the end of dialogue body content.
\newcommand{\xmAfterDialogueStyle}{}% Style hook for after dialogue layout.
\newenvironment{dialogue}{%
   \xmBeforeDialogueStyle%
   \renewcommand\descriptionlabel[1]{\xmDialogueLabelFormat{##1}}
   \xmDialogueBodyBegin%
   \begin{description}%
}{%
   \end{description}%
   \xmDialogueBodyEnd%
   \xmAfterDialogueStyle%
}
%%
%%%%%%%% The following is from instructornotes.dtx
%%
\newcommand{\xmBeforeInstructorIntroStyle}{}% Style hook for before visible instructor introduction layout.
\newcommand{\xmInstructorIntroBodyBegin}{}% Style hook for at the start of visible instructor introduction body content.
\newcommand{\xmInstructorIntroBodyEnd}{}% Style hook for at the end of visible instructor introduction body content.
\newcommand{\xmAfterInstructorIntroStyle}{% Default instructor-block bottom decoration.
   \par\addvspace{.5ex}\nobreak\noindent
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
\let\xm@defaultInstructorEndStyle\xmAfterInstructorIntroStyle
\newcommand{\xmBeforeInstructorNotesStyle}{}% Style hook for before visible instructor notes layout.
\newcommand{\xmInstructorNotesBodyBegin}{}% Style hook for at the start of visible instructor notes body content.
\newcommand{\xmInstructorNotesBodyEnd}{}% Style hook for at the end of visible instructor notes body content.
\let\xmAfterInstructorNotesStyle\xmAfterInstructorIntroStyle% Style hook for after visible instructor notes layout.

\ifonline
   \expandafter\@firstoftwo
\else
   \expandafter\@secondoftwo
\fi
{\let\xm@ifShowInstructorNotes\ifxmShowInstructorNotes}
{\def\xm@ifShowInstructorNotes{\ifxmShowInstructorNotes}}
\newcommand{\xm@instructorBegin}[6]{%
   \xm@ifShowInstructorNotes
      \ifonline
         \xm@visibleAuxBlock{}{\item[\hskip \labelsep\bfseries \GetTranslation{#1}:\hspace{2ex}]}%
            {}{}{\xm@defaultInstructorEndStyle}%
      \else
         \xm@visibleAuxBlock{#3}{\item[\hskip \labelsep\bfseries \GetTranslation{#1}:\hspace{2ex}]}%
            {#4}{#5}{#6}%
      \fi
   \else
      \xm@hiddenAuxBlock{#2}%
   \fi
}
\newenvironment{instructorIntro}{%
   \ifxmIgnoreHiddenIntroSpace
      \let\xm@introHiddenEnd\ignorespacesafterend
   \else
      \let\xm@introHiddenEnd\relax
   \fi
   \xm@instructorBegin{Instructor Introduction}{\xm@introHiddenEnd}%
      {\xmBeforeInstructorIntroStyle}{\xmInstructorIntroBodyBegin}{\xmInstructorIntroBodyEnd}{\xmAfterInstructorIntroStyle}%
}{\xm@auxEnd}
\newenvironment{instructorNotes}{%
   \xm@instructorBegin{Instructor Notes}{}%
      {\xmBeforeInstructorNotesStyle}{\xmInstructorNotesBodyBegin}{\xmInstructorNotesBodyEnd}{\xmAfterInstructorNotesStyle}%
}{\xm@auxEnd}
%%
%%%%%%%% The following is from xkcd.dtx
%%
\newcommand{\xmXkcdFormat}[1]{#1}% Style hook for XKCD fallback content.
\newcommand{\xkcd}[1]{\xmXkcdFormat{#1}}
%%
%%%%%%%% The following is from foldable.dtx
%%
%% Foldable content: one author interface in both backends.
\newcommand{\xmBeforeFoldableStyle}{}% Before the PDF block.
\newcommand{\xmFoldableTitleStyle}[1]{\par\noindent\textbf{#1}\par}% PDF title.
\newcommand{\xmFoldableBodyBegin}{}% Start of PDF body.
\newcommand{\xmFoldableBodyEnd}{}% End of PDF body.
\newcommand{\xmAfterFoldableStyle}{}% After the PDF block.
\newcommand{\xmFoldableDefaultTitle}{\GetTranslation{Additional content}}% Online label when no title is supplied.
% Standard LaTeX2e key definitions and kvsetkeys entry parser.
\newcommand{\xm@foldableTitle}{}
\newcommand{\xm@foldableError}[1]{%
   \PackageError{ximera}{Foldable: #1}{Use initial=open/closed, title=..., or a bare title.}%
}
%% Title processing is handled by a separate command so that both the
%  explicit title key and the shorthand syntax (a title supplied without
%  a key-value pairing) can use the same processing logic.
\newcommand{\xm@foldableSetTitle}[1]{%
   \ifxm@foldableTitleSeen
      \xm@foldableError{Duplicate title}%
   \else
      \xm@foldableTitleSeentrue
      \def\xm@foldableTitle{#1}%
      % Check for a blank title without expanding its authored content.
      \edef\xm@foldableTitleCheck{\detokenize{#1}\space}%
      \edef\xm@foldableTitleCheck{\expandafter\zap@space\xm@foldableTitleCheck \@empty}%
      \ifx\xm@foldableTitleCheck\@empty
         \xm@foldableTitleBlanktrue
      \else
         \xm@foldableTitleBlankfalse
      \fi
   \fi
}
\define@key{xmFoldable}{title}{\xm@foldableSetTitle{#1}}
\define@key{xmFoldable}{initial}{%
   \ifxm@foldableInitialSeen
      \xm@foldableError{Duplicate initial key}%
   \else
      \xm@foldableInitialSeentrue
      \def\xm@foldableState{#1}%
      \def\xm@foldableOpenValue{open}%
      \def\xm@foldableClosedValue{closed}%
      \ifx\xm@foldableState\xm@foldableOpenValue
         \xm@foldableOpentrue
      \else\ifx\xm@foldableState\xm@foldableClosedValue
         \xm@foldableOpenfalse
      \else
         \xm@foldableError{initial must be open or closed}%
      \fi\fi
   \fi
}
% kvsetkeys reports a bare entry via \kv@value=\relax. Dispatch explicit
% keys directly to their xkeyval handlers; no second parse or expansion.
\newcommand{\xm@foldableParseEntry}[2]{%
   \ifx\kv@value\relax
      \xm@foldableSetTitle{#1}%
   \else
      \ifcsname KV@xmFoldable@\detokenize{#1}\endcsname
         \csname KV@xmFoldable@\detokenize{#1}\endcsname{#2}%
      \else
         \xm@foldableError{Unknown key '\detokenize{#1}'}%
      \fi
   \fi
}
\newcommand{\xm@foldableOptions}[1]{%
   \let\xm@foldableTitle\@empty
   \xm@foldableTitleSeenfalse
   \xm@foldableInitialSeenfalse
   \xm@foldableTitleBlanktrue
   \ifxmFoldableDefaultOpen\xm@foldableOpentrue\else\xm@foldableOpenfalse\fi
   \kv@parse{#1}{\xm@foldableParseEntry}%
}
\newcommand{\xm@foldableTitleTF}{%
   \ifxm@foldableTitleBlank
      \expandafter\@firstoftwo
   \else
      \expandafter\@secondoftwo
   \fi
}
\newenvironment{foldable}[1][]{%
   \xm@foldableOptions{#1}%
   \xmBeforeFoldableStyle%
   \xm@foldableTitleTF{}{\expandafter\xmFoldableTitleStyle\expandafter{\xm@foldableTitle}}%
   \xmFoldableBodyBegin%
}{%
   \xmFoldableBodyEnd\xmAfterFoldableStyle%
}
% Deprecated compatibility interface: one renderer, not a separate disclosure system.
% The common two-braced-argument form takes legacy CSS class and title.
% A single braced argument is treated as the historical class, not a title.
% Optional groups permit the old no-argument form, with the usual ambiguity
% if the content itself starts with a braced group.
\newcommand{\xm@expandableLegacyClass}[1]{%
   \@ifnextchar\bgroup
      {\xm@expandableLegacyTitle}%
      {\begin{foldable}}%
}
\newcommand{\xm@expandableLegacyTitle}[1]{%
   \begin{foldable}[title={#1}]%
}
\newenvironment{expandable}{%
   \ClassWarning{ximera}{Deprecated expandable environment; use foldable instead}%
   \@ifnextchar\bgroup
      {\xm@expandableLegacyClass}%
      {\begin{foldable}}%
}{%
   \end{foldable}%
}
%%
%%%%%%%% The following is from interactives/sagemath.dtx
%%
\IfFileExists{sagetex.sty}{\RequirePackage{sagetex}}{}
%% Pre-202412: .jax file written in non-\HCode, and in a next run inserted by ximera.cfg in .html file
%% Post-202501: .mjax file written only in \HCode, and in luaxake post-processing inserted in .html file
%%   ( used luaxake rather than sed ...)
\newwrite\myfile
\ifonline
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

\newenvironment{ungraded}{}{}
%%
%%%%%%%% The following is from localization.dtx
%%
%% Ximera labels follow Babel's active language when Babel is loaded.
%  To add a language, copy src/localization/xmDictionary-english.trsl to
%  xmDictionary-<babel-language>.trsl and register the translated labels
%  for that language (omit the English-only fallback declarations).
\newcommand{\xm@loadDictionary}[1]{%
   \ifcsname xm@dictionaryChecked@#1\endcsname\else
      \InputIfFileExists{xmDictionary-#1.trsl}{}{%
         \PackageWarning{Localization}{No Ximera dictionary xmDictionary-#1.trsl found; using English fallback}%
      }%
      % Keep this marker local, just like the dictionary's translation definitions.
      \expandafter\def\csname xm@dictionaryChecked@#1\endcsname{}%
   \fi
}
% Common Babel aliases and dialects whose Ximera dictionaries use another name.
\@namedef{xm@dictionaryAlias@american}{english}
\@namedef{xm@dictionaryAlias@australian}{english}
\@namedef{xm@dictionaryAlias@british}{english}
\@namedef{xm@dictionaryAlias@canadian}{english}
\@namedef{xm@dictionaryAlias@newzealand}{english}
\@namedef{xm@dictionaryAlias@UKenglish}{english}
\@namedef{xm@dictionaryAlias@USenglish}{english}
\@namedef{xm@dictionaryAlias@francais}{french}
\@namedef{xm@dictionaryAlias@canadien}{french}
\@namedef{xm@dictionaryAlias@acadian}{french}
\@namedef{xm@dictionaryAlias@frenchle}{french}
\@namedef{xm@dictionaryAlias@portuges}{portuguese}
\@namedef{xm@dictionaryAlias@brazilian}{brazil}
\newcommand{\xm@loadCurrentDictionary}{%
   % Use Babel's actual language name, which is also used by translations.
   \edef\xm@dictionaryLanguage{\languagename}%
   \IfFileExists{xmDictionary-\xm@dictionaryLanguage.trsl}{}{%
      \ifdefined\localename
         \IfFileExists{xmDictionary-\localename.trsl}{\edef\xm@dictionaryLanguage{\localename}}{}%
      \fi
      \ifcsname xm@dictionaryAlias@\xm@dictionaryLanguage\endcsname
         \edef\xm@dictionaryLanguage{\csname xm@dictionaryAlias@\xm@dictionaryLanguage\endcsname}%
      \fi
   }%
   \expandafter\xm@loadDictionary\expandafter{\xm@dictionaryLanguage}%
}
\AddToHook{begindocument/before}{%
   \@ifpackageloaded{babel}{%
      \RequirePackage{translations}%
      \xm@loadDictionary{english}% Register the English translations and fallback first.
      \xm@loadCurrentDictionary
      % Use Babel's language-change hook rather than redefining \selectlanguage.
      \AddBabelHook{ximera-localization}{afterextras}{\xm@loadCurrentDictionary}%
   }{%
      \providecommand{\GetTranslation}[1]{#1}% Without Babel, use the authored English label.
   }%
}
%%
%%%%%%%% The following is from preamble.dtx
%%
%% Search parent directories so that activities compiled independently
%  can locate shared course files using the same input paths as when
%  they are compiled as part of a xourse.
\def\input@path{{./}{../}{../../}{../../../}}

%% Optional course files share one lookup and logging mechanism.
%  The loader passes the resolved filename to the appropriate reader.
%  Missing files are ordinary: the built-in defaults remain in effect.
\newcommand{\xm@loadOptionalFile}[3]{%
   \IfFileExists{#2}{%
      \typeout{Loading Ximera #1 #2}%
      \expandafter#3\expandafter{\@filef@und}%
   }{%
      \typeout{Info: No Ximera #1 loaded (#2)}%
   }%
}
\newcommand{\xm@inputDefaultTeX}[1]{%
   \input{#1}%
   \makeatletter% An authored preamble may have changed the @ catcode.
}

% Load shared LaTeX definitions first in either backend.
% The preamble may configure or disable the backend-specific styles.
\providecommand{\xmDefaultPreamble}{xmPreamble.tex}
\ifxmLoadPreamble
   \xm@loadOptionalFile{defaultPreamble}{\xmDefaultPreamble}\xm@inputDefaultTeX
\fi

\providecommand{\xmDefaultPrintstyle}{xmPrintstyle.sty}
\providecommand{\xmDefaultCSS}{xmCSS.css}
% Keep the existing PDF printstyle load point: class initialization after
% the shared preamble, before the author document's ordinary preamble.
\ifonline\else
   \ifxmLoadPrintstyle
      \xm@loadOptionalFile{defaultPrintstyle}{\xmDefaultPrintstyle}\xm@inputDefaultTeX
   \fi
\fi

% The HTML adapter calls this when the body begins, after the author
% preamble. CSS is read as text by ximera.cfg, never executed as LaTeX.
\newcommand{\xm@loadDefaultCSS}{%
   \ifxmLoadCSS
      \xm@loadOptionalFile{defaultCSS}{\xmDefaultCSS}\xm@copyDefaultCSS
   \fi
}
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
