# BACKLOG

Input of `tools/next-work`. Line format: `- [ ] <kind> <id> [paths=<glob>,<glob>] [trial] [sendback] -- text`.
Only the section of the current milestone is read. Order is priority.

## M0

- [x] task M0/claude-md-and-enforcement paths=CLAUDE.md,.claude/** -- CLAUDE.md, settings, hooks (§8.3)
- [x] task M0/repository-skeleton -- licenses, package, tools, harness, workflows, RULEBOOK, ADRs (§9.1)

## M1

- [ ] task M1/ProbeKit paths=conformance/ProbeKit/** trial -- Recorder with record/snapshot/screenshot, JSON output with 6-decimal rounding, virtual clock and RunLoop helpers; same source builds on the Mac (Swift 6.2) and Linux (§7.1)
- [ ] task M1/gen-registry paths=tools/gen-registry trial -- generate the probe registration table from conformance/probes and conformance/holdout; ids from paths (§7.1)
- [ ] task M1/comparator paths=tools/conform,tools/comparator/** trial -- make conform: comparison rules of §7.3, results PASS/FAIL/NO_GOLDEN/QUARANTINED/TRAP, STATUS.json, PASSING.txt, ratchet, HOLDOUT and FILTER (§7.3, §7.4, §2.3.4)
- [ ] task M1/OracleHost paths=oracle/OracleHost/**,oracle/run.sh -- simulator host app and oracle/run.sh: build, dedicated device, 3 runs, goldens only on exact agreement, quarantine, environment check (§7.2)
- [ ] task M1/oracle-daemon-run paths=harness/oracle-daemon,oracle/** -- the run job kind: sync probe sources to the Mac, run oracle/run.sh, fetch results, cache by probe-source and environment hash, screenshot route to R2 (§4.5, §7.8)
- [ ] task M1/linux-probe-runner paths=conformance/ProbeKit/**,tools/conform -- build and run the registered probes on Linux through the build daemon, producing the same result JSON as the oracle (§7.1)
- [ ] task M1/target-apps paths=tools/clone-apps -- clone the 20 TARGET_APPS at pinned commits into apps/<name>/src (gitignored), record the commits in apps/PINS.json (§9.2)
- [ ] task M1/api-usage paths=tools/api-usage -- tally imports and member references with swift-syntax; per-app counts of @objc, #selector, #if os(iOS), ObjC sources; write docs/api-usage.md (§9.1 M1)
- [ ] area Foundation/String -- value-type Foundation probes, first of the M1 set of 300 (§9.1 M1)
- [ ] area Foundation/Data
- [ ] area Foundation/Date
- [ ] area Foundation/Calendar
- [ ] area Foundation/DateFormatter
- [ ] area Foundation/NumberFormatter
- [ ] area Foundation/JSONEncoder
- [ ] area Foundation/JSONDecoder
- [ ] area Foundation/URL
- [ ] area Foundation/URLComponents
- [ ] area Foundation/IndexSet
- [ ] area Foundation/Measurement
- [ ] area Foundation/ISO8601DateFormatter
- [ ] area Foundation/PropertyListEncoder
- [ ] task M1/judge-verification paths=tools/conform,conformance/** -- prove the judges: all probes agree over 3 Mac runs, 10 deliberately broken implementations are each detected as FAIL, a deliberately broken probe is detected as a ratchet violation (§9.1 M1)
