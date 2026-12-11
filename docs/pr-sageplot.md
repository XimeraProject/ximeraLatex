# Passive Sage plot support

Accept zero, one or two optional arguments to sageplot in HTML, emitting inert text/x-sage-plot markers with the plot expression. No remote execution or renderer is required by this contract. Ordinary SageTeX PDF compilation is unchanged. The obsolete sageCell/sageOutput widget retirement belongs to housekeeping, not this branch. Run check-generated.sh and check-sageplot.sh (requires SageTeX); additionally verify actual SageTeX PDF generation with Sage on a representative course. The dedicated check is opt-in because SageTeX is optional in normal installations.
