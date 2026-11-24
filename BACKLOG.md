# BACKLOG

Input of `tools/next-work`. Line format: `- [ ] <kind> <id> [paths=<glob>,<glob>] [trial] [sendback] [critical] -- text`.
Only the section of the current milestone is read. Order is priority.

## M0

- [x] task M0/claude-md-and-enforcement paths=CLAUDE.md,.claude/** -- CLAUDE.md, settings, hooks (§8.3)
- [x] task M0/repository-skeleton -- licenses, package, tools, harness, workflows, RULEBOOK, ADRs (§9.1)

## M1

- [x] task M1/merge-dirty-shard paths=harness/merge-request,harness/tests/** -- cycle 4: M1/ProbeKit and M1/gen-registry passed review and fixing but harness/merge-request refused them unjudged because another unit of the same run still had uncommitted files in the shard, and task-loop then reverted them; make the merge request judge a unit whenever the uncommitted files in the shard lie outside the paths its commits touch (it replays commits, so they cannot leak), keep refusing when they overlap, and report a refusal that came before judging as lost, not sendback
- [ ] task M1/workflow-lost-status paths=.claude/workflows/** sendback -- regenerate under R52, R53, R54 (rule-amend-7): revise the merged code against the new rules; review finding (cycle 5, M1/merge-dirty-shard): harness/merge-request now returns status merged/lost/sendback and judged, but the MERGE schema of task-loop, area-loop, burndown, compile-fix and rule-amend holds only merged/reason/detail and finish() reverts the unit and returns sendback for every merged=false; add status to the schema in all five workflows, return lost without harness/item revert when status is lost (PROMPT_AMENDMENTS item 17), and decide a separate outcome or a bound for refusals that retrying cannot clear (no commits tagged for the item, unit already merged)
- [x] task M1/ProbeKit paths=conformance/ProbeKit/** sendback -- regenerate under R44, R45, R46, R48, R49, R51: revise the merged code against the new rules; Recorder with record/snapshot/screenshot, JSON output with 6-decimal rounding, virtual clock and RunLoop helpers; the same source builds on the Mac (Swift 6.2) and on Linux (§7.1)
- [x] task M1/gen-registry paths=tools/gen-registry sendback -- regenerate under R44, R46, R48, R49, R50, R51: revise the merged code against the new rules; generate the probe registration table from conformance/probes and conformance/holdout; ids from paths (§7.1)
- [x] task M1/comparator paths=tools/conform,tools/comparator/** sendback -- regenerate under R48, R49, R51 (R44-R47 pass merged in cycle 4): revise the merged code against the new rules; make conform: comparison rules of §7.3, results PASS/FAIL/NO_GOLDEN/QUARANTINED/TRAP, STATUS.json, PASSING.txt, --ratchet, --filter, --holdout, and the merge gate --gate defined in PROMPT_AMENDMENTS.md item 14 (§7.3, §7.4, §2.3.4)
- [ ] task M1/probekit-build paths=Package.swift,Makefile,conformance/ProbeKit/**,tools/gen-registry sendback -- regenerate under R52, R54 (rule-amend-7): revise the merged code against the new rules; ProbeKit merged without ever being compiled (trial finding, cycle 2): add the ProbeKit and ProbeKitTests targets to Package.swift, make harness/build-request --test compile and run conformance/ProbeKit/Tests, fix what fails; settle the probe function signature between ProbeKit and the gen-registry table (@MainActor/async/throws, one RegisteredProbe type); run tools/gen-registry over the real tree in make check
- [ ] task M1/workflow-commit-check paths=.claude/workflows/** sendback -- regenerate under R52, R53, R54 (rule-amend-7): revise the merged code against the new rules; trial finding (cycle 2): the M1/ProbeKit implementer returned without committing and both reviewers were given an empty item diff; in task-loop, area-loop and burndown, stop a unit as lost before review when the implementer reports committed=false or harness/item diff is empty, and tell the fixer to report (not silently skip) a must-fix whose file lies outside the unit paths
- [x] task M1/item-trailer-block paths=harness/item,harness/git-hooks/**,harness/merge-request,harness/tests/** -- cycle 6 (ADR-0015): two fixer commits carried `Item: <id>`, a blank line, then `Co-Authored-By:`; harness/git-hooks/commit-msg accepted them, but git reads only the last paragraph as trailers, so harness/item and the merge queue did not see them and the units were merged without their must-fix fixes; make the hook reject an Item line outside the last trailer block, and make harness/merge-request refuse (not judged) a unit while an unmerged commit of the shard without a readable Item trailer touches the paths of the unit's commits; tests for both
- [ ] task M1/implementer-commit-mark paths=harness/item,harness/commit-template.txt,harness/git-hooks/**,.claude/workflows/**,harness/tests/** -- declined must-fix (cycle 6, M1/workflow-commit-check): in area-loop the spec author, the oracle helper and the probe-fix agent commit under the same Item trailer as the implementer, so the empty-diff check cannot tell an implementer that committed nothing and a retry after a lost stage cannot progress; give harness/item a way to select the commits of one stage (for example a second trailer `Stage: <name>`) and use it in area-loop before review
- [ ] task M1/rulebook-r53-step paths=RULEBOOK.md -- cycle 7: R53 cites `harness/CYCLE.md` step 5 for the procedure and bound of a merge-request refusal, but that procedure is step 7 (step 5 is shard sync and next-work); correct the reference
- [x] task M1/OracleHost paths=oracle/OracleHost/**,oracle/run.sh -- simulator host app and oracle/run.sh: build, dedicated device, 3 runs, goldens only on exact agreement, quarantine, environment check against ORACLE_ENV.json (§7.2)
- [ ] task M1/oracle-daemon-run paths=harness/oracle-daemon,harness/oracle-request,oracle/** -- the run job kind: sync probe sources from the requesting worktree to the Mac, run oracle/run.sh, write goldens into the requesting worktree (holdout goldens under goldens/_holdout), cache by probe-source and environment hash, screenshot route to R2 (§4.5, §7.2, §7.8)
- [ ] task M1/linux-probe-runner paths=conformance/ProbeKit/**,tools/conform,Package.swift -- build and run the registered probes on Linux through the build daemon, producing the same result JSON as the oracle (§7.1)
- [ ] task M1/target-apps paths=tools/clone-apps -- clone the 20 TARGET_APPS at pinned commits into apps/<name>/src (gitignored), record the commits in apps/PINS.json (§9.2)
- [ ] task M1/api-usage paths=tools/api-usage -- tally imports and member references with swift-syntax; per-app counts of @objc, #selector, #if os(iOS), ObjC sources; write docs/api-usage.md (§9.1 M1)
- [ ] task M1/judge-hardening paths=tools/lint-integrity,tools/license-check,harness/build-daemon,harness/oracle-daemon -- lint-integrity: public init/subscript/operator/extension members against api-docs, a check for silent stubs (§2.3.2), block comments in the excuse check; license-check: .package(name:url:), .package(path:), linked libraries, license file versus declared license; tests for each
- [ ] area Foundation/IndexSet trial -- value-type Foundation probes, part of the M1 set of 300; trial run of area-loop on 3 small areas (§4.6, §9.1 M1)
- [ ] area Foundation/URLComponents trial
- [ ] area Foundation/Measurement trial
- [ ] area Foundation/String
- [ ] area Foundation/Data
- [ ] area Foundation/Date
- [ ] area Foundation/Calendar
- [ ] area Foundation/DateFormatter
- [ ] area Foundation/NumberFormatter
- [ ] area Foundation/JSONEncoder
- [ ] area Foundation/JSONDecoder
- [ ] area Foundation/URL
- [ ] area Foundation/ISO8601DateFormatter
- [ ] area Foundation/PropertyListEncoder
- [ ] task M1/judge-verification paths=tools/conform,conformance/** -- prove the judges: all probes agree over 3 Mac runs, 10 deliberately broken implementations are each detected as FAIL, a deliberately broken probe is detected as a ratchet violation (§9.1 M1)
