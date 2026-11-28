# RULEBOOK

One sentence per rule. Every worker reads this before working. Rules are added by the supervisor and
the `rule-amend` workflow when the same review finding recurs (PROMPT.md §4.4); the section in
parentheses is where the rule comes from.

## Sources of truth

- R1. Take every fact about Apple behavior from the official documentation, Apple's official OSS, or an oracle observation, and cite which one in the spec memo (§2.1.4).
- R2. When the documentation and the simulator disagree, implement what the simulator does, even if it looks like a bug (§3).
- R3. Write spec memos in your own words with URLs, and never paste documentation text (§2.1.5).
- R4. Never read, search, or copy SDK headers, `.swiftinterface`, or `.tbd` files, and never run symbol-extraction tools on Apple software (§2.1.2).
- R5. Never look at or borrow from third-party reimplementations of Apple frameworks (§2.2.1).
- R6. Do not implement an API that has no documentation page; record it in `docs/known-gaps.md` (§3).

## Implementation

- R7. Start every Nashi source file with `SPDX-License-Identifier: Apache-2.0` (§2.2).
- R8. Give a declared but unimplemented API the body `nashiUnimplemented("<Type.member>")`, naming the API in full, and nothing else (§2.3.2).
- R9. Never return a made-up value or silently do nothing where real behavior is missing (§2.3.2).
- R10. Never branch on a probe name, a golden value, or a specific test input under `Sources/` (§2.3.1).
- R11. Fix the cause in the implementation; never edit a probe or a golden to make it pass (§2.3.3).
- R12. If a piece of code needs a paragraph to justify it, redesign it instead of writing the paragraph (§2.3.5).
- R13. Expose no public symbol that is missing from `api-docs/<Module>.json` (§7.5).
- R14. Use an allowlisted FOSS library for generic machinery, and write yourself only the layer that matches Apple's API shape and behavior (§2.2.2).
- R15. Record every new dependency in `THIRD_PARTY_NOTICES.md` and an ADR before using it (§2.2.7).
- R16. Until M2 is complete, write only pure Swift that builds with the unmodified official toolchain (§6.3).
- R17. Drive time only through the virtual clock; never read the wall clock in framework code (§8 L3).
- R62. Where the code must behave in a way that neither a cited source nor a golden decides (the value of a mirror child, a description, a branch no public probe reaches, a call the memo lists as not probed), take the behavior the documentation permits that assumes the least, and name the case under "Not probed" in the spec memo with the inputs that would settle it, so that the choice is on record as unobserved and the next run of the area can probe it (trial findings of cycles 19 to 21, §2.3.2, R59).
- R63. Before review, the implementer brings the spec memo up to date with the oracle run: each "Unspecified" item whose answer the implementation uses states that answer and the public probe whose golden shows it, a documented statement the simulator contradicts says so, and no line still describes the state before the run (trial findings of cycles 20 and 21, R1, R2).

## Probes

- R18. Name a probe function `probe_` plus its path with `/` replaced by `_`, so `Combine/Operators/map_basic` is `probe_Combine_Operators_map_basic` (§7.1).
- R19. Make one probe check exactly one behavior and finish within one second (§7.1).
- R20. Never depend on the current time, random numbers, the network, locale or time-zone defaults, or absolute paths in a probe; set locale and time zone explicitly (§7.1).
- R21. Advance time in a probe with the virtual clock or by driving the RunLoop explicitly, never by sleeping (§7.1).
- R22. Record only values that can be made into JSON, and expect floating-point numbers to be rounded to 6 decimal places (§7.1).
- R23. Use `r.snapshot` for UI structure, and never compare what the system draws pixel by pixel (§7.1, §1).
- R24. Sample RGBA only from content you drew yourself, at points well inside or outside shapes and away from anti-aliased edges (§7.1).
- R25. Name the test fonts in `conformance/fonts/` explicitly in probes that check text layout strictly, and put system-font probes under `probes/<Module>/SystemFont/` (§7.1).
- R26. Write at least three probes per public symbol (normal, boundary, interaction) and one per "unspecified" item of the spec memo (§7.6).
- R27. Put about one probe in five into `conformance/holdout/`, chosen so that the holdout covers the same behaviors as the public set (§7.4).
- R28. Treat an oracle build error as proof that the probe has an API name or type wrong, and correct `api-docs` from the diagnostic (§7.2).
- R29. Call only public, documented APIs from probes (§2.1.1).
- R59. For every "Unspecified" item of the spec memo, write a public probe whose inputs make the answers the memo leaves open come out differently and which records the value that tells them apart, so that the golden settles the item (trial findings of cycle 11, §7.6).
- R60. Give every behavior a holdout probe observes a public probe that observes the same behavior with other inputs, and state in the memo only the holdout coverage that the files show, so that the holdout never holds the only answer to an item (trial findings of cycle 11, §7.4).
- R61. In a baseline area write only the spec memo, the `api-docs` entries, the probes, and their goldens, and nothing under `Sources/` (PROMPT_AMENDMENTS item 24).
- R64. When a probe ends the oracle host's process and the fault is not in the probe's own code, the author does not only discard it: the memo records under "Ended the process" the call, the type and state of its receiver, and the inputs, and public probes that stop one step short of that call or give it the nearest other inputs and states take its place, so that goldens bound the case on every side, and the implementation then traps for exactly the recorded case and treats every case reached only by analogy (another type, another state, another input) as "Not probed" under R62 (review findings of cycles 19 to 25, §7.2 step 5, §7.6 step 5, R2).

## Working together

- R30. Edit only the files your workflow assigned to you, inside your shard's worktree (§4.5).
- R31. Commit by explicit path (`git commit -F - -- <paths>`) with a message in the form of `harness/commit-template.txt`: the subject `[M<n>][<module>] <summary>` in at most 72 characters, a blank line, a description of what changed and why, a blank line, and the trailer `Item: <id>` naming your unit (§2.4, §5).
- R32. Build only with `harness/build-request`, and reach the Mac only with `harness/oracle-request` (§4.5).
- R33. Report what a judge printed, not what you expect it to print; a self-report never decides pass or fail (§4.1).
- R34. When unsure, decide by the table in PROMPT.md §3, write an ADR in `DECISIONS.md`, and continue without asking (§3).
- R35. Keep screenshots out of git; they go only to the R2 bucket through the oracle daemon (§7.8).
- R36. Never make a change that causes a probe listed in `conformance/PASSING.txt` to fail (§2.3.4).
- R37. Use only officially released Xcode and runtimes, never a beta, and never install, update, or accept anything on the Mac (§2.1.7, §2.4).
- R38. Never copy fonts, icons, images, audio, or any other Apple asset into the repository or off the Mac (§2.1.8, §2.1.9).
- R39. Launch agents only as `nashi-*` agent types, which fix the model; never use a built-in agent type, because it may pick a model that is not permitted (§4.4.1).
- R40. Keep a unit's commits independent of other unmerged units, because the merge queue replays only the commits carrying the unit's `Item:` trailer onto main (§4.5).
- R41. Write probe and ProbeKit source in the Swift 6.2 language so that Xcode's compiler and the Linux toolchain both accept it (ADR-0003).
- R42. Let `harness/merge-request` and `harness/cycle-done` push `main` to `origin/main` after every merge and cycle, and never push any other way, branch, or remote (PROMPT_AMENDMENTS item 18).
- R43. Reach a patent-royalty codec (HEVC/HEIC and the like) only through an optional, system-installed shared library found with `pkg-config`, never vendored, never required, and still under an allowlisted or dynamically linked LGPL license; trap with `nashiUnimplemented` when the library is absent (PROMPT_AMENDMENTS item 20).

## Judges and tools

- R44. Make a judge, tool, or ProbeKit helper stop with a diagnostic and a failing result when an input is missing, unreadable, malformed, or duplicated, and never treat it as empty, drop it unreported, or let the check pass, except that a state whose outcome PROMPT.md or PROMPT_AMENDMENTS.md defines gets exactly that outcome, reported by name: a probe without a golden is `NO_GOLDEN`, a quarantined probe is `QUARANTINED`, and the skips and allowances of amendment items 19 and 20 apply only under the conditions written there (review findings, §4.1, §7.2, §7.3).
- R45. Decide and test what every numeric input does when it is NaN, infinite, or out of range, so that it fails the one probe or call it belongs to instead of hanging, crashing the run, or being written as an ordinary value (review findings, §7.1, §7.3).
- R46. When a unit's code disagrees with what `PROMPT.md`, `PROMPT_AMENDMENTS.md`, `CLAUDE.md`, `RULEBOOK.md`, or a spec memo requires of it, change the code and never the requirement, cover each requirement with a test of the real path, and correct a doc comment, docstring, or README sentence in the unit's own files only when none of those documents requires what it says (review findings, §2.4, §4.1).
- R47. Keep the cost of every test input bounded, and run through `harness/limited` any script or test that handles huge exponents, sizes, or counts, because one process that allocates without limit takes the whole session down with it (cycle 3, ADR-0013).
- R48. Never delete, invert, or loosen a test or a check that an earlier commit added, and make any test that replaces another drive the same public entry point and assert at least as much; the one exception is a test whose assertion contradicts a sentence of `PROMPT.md`, `PROMPT_AMENDMENTS.md`, `CLAUDE.md`, or `RULEBOOK.md` that the commit message names, allowed only when none of those documents requires what the test checks (where two of them disagree the earlier in that order decides, so a `RULEBOOK.md` sentence never removes a test of what a document above it requires), and it never covers a probe, a golden, a quarantine entry, a comparator tolerance, the hook and deny-rule integration tests, `tools/lint-integrity`, `tools/claudemd-check`, or any other check that enforces PROMPT.md §2, which change only as §2.3 item 3, §7.2, §7.3, §8.3, and PROMPT_AMENDMENTS item 15 allow (review findings, §2.3.3, §4.1, §7.3, §8.3).
- R49. Decide and test what a judge or tool does with every kind of file-system entry it can meet where it expects a file or a directory (a symbolic link, a FIFO or other non-regular file, a directory that carries a file's suffix, a hidden name, names or suffixes that differ only in case), so that each is reported and fails what it belongs to instead of being skipped, followed, or opened in a way that blocks the run (review findings, §4.1).
- R50. Never decide what Swift source declares by scanning its text with regular expressions or a hand-written lexer: take a probe's id and function name from its path alone, and leave whether the declaration exists, is visible, and has the right type to the compiler's diagnostics or to swift-syntax (review findings, §7.1, §7.2).
- R51. When two units share a format or a convention (the result document and its record kinds, the probe function's type, what counts as a probe file, the line format of a list), state it in one document that both units cite, raise its version number with every incompatible change, and test each side against that document, never against what the other tool happens to do today (review findings, §7.1, §7.3).
- R52. Write every test so that it fails when the behavior its name states is removed or broken: no assertion inside a branch that may not run, no half that is skipped without being counted as a skip, no substring that another message or name also satisfies, and no limit tried on one side only (review findings, §4.1).
- R53. Decide and test what a workflow, harness step, or tool does when it runs again on a unit that an earlier run left partly done (commits already in the shard under the same `Item:` trailer, uncommitted files, a unit already merged, an id used before), so that the retry either continues from that state or stops with a named status that says what clears it, and never takes earlier work for its own or repeats finished work; a `lost` or `waiting-for-oracle` result still goes back on the queue uncounted and without a limit, as PROMPT_AMENDMENTS item 17 says, and only a state that running again cannot clear (a refusal by `harness/merge-request`) stops being retried, by the procedure and the bound of `harness/CYCLE.md` step 7 (review findings, §4.2, PROMPT_AMENDMENTS items 13 and 17).
- R54. Check the exit status of every command a judge, tool, hook, or workflow step runs, never read it through a pipe or an agent's paraphrase that hides it, and catch every error at the top level, so that a failure of the machinery itself gets its own diagnostic and its own exit status and is never reported as an empty result, as a status the tool documents for another outcome, or under a cause that did not occur (review findings, §4.1).
- R55. When a hook or tool must agree with how git reads the same bytes (a commit message, its trailers, a log record), hand git the exact bytes and use its answer, and never rebuild its reading with text-mode decoding, `strip()`, a line split, or a regular expression of your own (review findings, §4.5, PROMPT_AMENDMENTS items 13 and 21).
- R56. Write everything that names or quotes a holdout probe (its name, its path below the area, its source, its recorded values, its diagnostics and logs, its queue entry, its line in a registration table, a passing list, or a quarantine list, and the holdout pass counts of an area) only to files under a path the hooks keep implementers from reading (one that contains `conformance/holdout/` or `conformance/goldens/_holdout/`), in full, so that the probe's author, the fixer, the supervisor, and the merge queue still get every diagnostic and log that §7.2 and R28, R44, and R54 require and a holdout probe is ratcheted and quarantined by name exactly as a public one, while standard output, standard error, and every other file carry for the holdout nothing but the names of the failed areas and the path of that protected file, and test what each kind of result and each diagnostic exposes for a holdout probe (review findings, §7.2, §7.4, PROMPT_AMENDMENTS items 1 and 14).
- R57. Decide and test what becomes of the working output an earlier run left for the same id (a result file, a cache entry, a queue entry, a screenshot key, files on the Mac) when a later run settles another outcome or an input it came from has changed or expired, so that the tool that owns the output replaces it, removes it, or fails naming it, where the inputs of an oracle result are exactly the probe source and the environment of the §4.5 cache key (an entry whose key matches is replayed, reported as cached together with the entry that holds it, and never run again, and an entry whose key does not match is never replayed); this rule gives no tool leave to change a golden, a line of a passing list, or a line of a quarantine list, which change only as §2.3 items 3 and 4, §7.2, and PROMPT_AMENDMENTS item 15 allow, so a tool that finds one of them disagreeing with a later outcome fails naming it, and a listed probe that no longer passes is a ratchet violation that sends the change back, never a line to drop (review findings, §2.3.3, §2.3.4, §4.5, §7.2, §7.8).
- R58. In code that both the Mac and Linux run (ProbeKit, the oracle host, probes), decide whether a value is a boolean, an integer, or a floating-point number in a way that gives the same answer under Darwin's Foundation and under swift-corelibs-foundation, never by the identity of an `NSNumber` or by a cast that bridges on one platform only, and test each kind where another is expected, bare, inside an optional, and inside a collection (review findings, §7.1, §7.3).
