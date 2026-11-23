# NOTES_FOR_HUMAN.md

Reports for the human. No reply is awaited. Newest first.

## 2026-11-23 — M0 bootstrap done on Fable 5.2; supervisor loop started

- The earlier note (first session launched on Opus 5.5, nothing written) is resolved: this session ran on `claude-fable-5-2`.
- **No stop condition is set.** `STOP_AFTER_MILESTONE` and `STOP_AFTER_DAYS` are empty, so the loop runs toward M15 with no time limit and keeps using the subscription. To bound it, set either variable in `~/.nashi.env`; to stop at once, kill the tmux window `nashi-supervisor`.
- **Installed in the Linux container** (it had no compiler): Swift 6.4.3 from swift.org under `~/.local/toolchains`, and the Ubuntu packages `make clang lld cmake ninja-build pkg-config nodejs fonts-morisawa-bizud-gothic` plus Swift's library prerequisites. Nothing was installed or changed on the Mac.
- **Pinned environment** (ADR-0003): Xcode 26.3 (17C529), iOS 26.2 (23C54), iPhone 17. The Mac's Xcode ships Swift 6.2.4 while Linux uses 6.4.3, the latest release; probe source has to stay within Swift 6.2.
- **Test fonts** (ADR-0004): BIZ UDGothic Regular/Bold, OFL 1.1, 9 MB in git.
- **One deviation to know about** (ADR-0007): before the model restriction existed, one documentation lookup about Claude Code settings ran on the built-in `claude-code-guide` agent, which used `claude-haiku-5-5`. Its answer was not relied on unverified; the settings now restrict models to Fable 5.2 and Opus 5.5.
- **Interpretations** made where PROMPT.md was silent are in `PROMPT_AMENDMENTS.md` (11 entries). The ones with the most effect: holdout goldens live in `conformance/goldens/_holdout/`; an added workflow `task-loop` handles infrastructure tasks; `readme-check` uses a fresh export of HEAD because no container runtime exists inside the container.
- Starting concurrency is 1 shard and 3 agents (6 cores).
