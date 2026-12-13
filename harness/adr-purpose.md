# ADR Purpose check, version 1

An ADR records its number, date, purpose, situation, decision, rationale and
rejected alternatives. In `DECISIONS.md`, a heading beginning `## ADR-` followed
by a decimal number opens an ADR. Its body extends to the next level-one or
level-two heading or the end of the file. The body must contain exactly one
line beginning `- Purpose:`, with non-whitespace text after the colon. The same
rule applies to every ADR number.

`make check` runs `harness/adr-purpose` on the worktree file.
`harness/commit-main` runs the same validator with `--for-commit` when the
commit pathspec selects `DECISIONS.md`. This mode checks the content after
Git's clean filters, before staging the selected paths. A validation failure
reports the offending ADR numbers on stderr and returns a failing status.
