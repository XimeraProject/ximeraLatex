# Free response option migration

The default given status becomes true. Use [given=false] (or legacy [false]) for an ordinary nongiven response, [given=true] or [given] for a given response. Existing [true]/[false] remain supported. The default can be set in the preamble with \\xmFreeResponseDefaultGivenfalse. Option state is scoped to each environment; online retains the response body and consumes the options. Run check-generated.sh and check-response-switches.sh. This is an intentional change in author-facing default behavior.
