<!-- SPDX-License-Identifier: Apache-2.0 -->
# Agent step, version 1

`harness/run-flow` invokes `harness/agent-run <role> [--schema <JSON>]`
with the task on stdin. The answer on stdout is one UTF-8 JSON line.
An unstructured answer is a nonblank string. A structured answer must
match the supplied schema. In a worker answer for the fix or area flow a summary must contain text, and a
probe author's `areas` lists distinct Module/Area names.
In the optional string `unmet`, state what the worker could not do of
the work this step was given and why later phases cannot go on from it.
What a later phase supplies is never `unmet`. Commit messages, the
summary and `NOTES_FOR_HUMAN.md` do not substitute for this field.

Use the optional array of strings `open` for points of the item's goal
that a later phase still has to make true or verify. Spec and probe
authors use it for missing goldens, unverified probes, or work still
assigned to the implementer. Implementers use it for points that only
the landing's judges can verify. Describe each point without identifying
any holdout probe. Codex structured output requires both fields. Use an
empty string for `unmet` and an empty array for `open` when unused.
See [item flow result](item-result.md).
The area flow also accepts the spec author's legacy nonblank string
answer, which carries neither field.

The optional `raisedAgain` (implementer) and `alreadyAnswered` (probe
author) fields are arrays of distinct earlier finding numbers. For
each `raisedAgain` number, give one sentence in `raisedAgainReasons`,
in the same order, explaining what the earlier answer and subsequent
goldens leave unsettled. Leave those findings out of `probeFindings`.
For each `alreadyAnswered` number, give the corresponding current
finding number in `alreadyAnsweredCurrent`, in the same order. This
also applies when the current finding was reworded. The driver refuses
a missing, blank, or multiline explanation and an absent or invalid
current finding match. Use empty arrays for unused fields in Codex's
strict schema. An absent field otherwise means an empty array.

Keep holdout names out of all four fields and the findings and answers
they refer to. The flow records disputes and withholds them from
further handoffs while it processes the remaining work. A dispute-only
step ends immediately. Otherwise the flow reports every dispute
together and ends stuck before Land. See the [item result](item-result.md).
The continuation includes newly available exchanges. A fresh task includes
the exchanges available to the role from the run's record.
Each reviewer starts fresh and receives its previous findings and the
implementer's following summary and probe findings, when available.
Before an author's answer enters implementer history, the driver checks
the formatted answer with the same holdout-name matcher used for review
findings. The driver also checks open points and explanations of rebase
stops during validation. A match refuses the answer and asks the worker
once more in its session to describe the probe by area only.
The refusal omits the answer and the probe name. This correction is
available after a retry for another failure. A second match ends the item
stuck. The runner captures raw harness output and the Codex final answer
in memory. The harnesses manage their own session transcripts (ADR-0195).

For flow invocations, `NASHI_WORKER_OUTPUT_FD` names an inherited, seekable
memory file descriptor. The runner appends each harness process's raw stdout
and stderr bytes, in that order, before decoding or interpreting either stream.
It does not pass the descriptor or its environment variable to the harness.
On a nonzero runner exit the flow retains those bytes and the runner's own
output in a uniquely named file in `harness/state/worker-exits/` (or the
configured state directory). The run references its absolute path. This
directory stays in place when the dispatcher retires the run to history.
Worker hooks protect the directory and the flow discards the memory capture
on a successful runner exit.

Exit 0 supplies an answer. Exit 1 reports no answer and exit 2 reports
bad arguments. Exit 143 reports a stopped session. Exit 75 means every session in the configured batch hit
a usage limit or service overload and the runner has already waited.
The driver repeats the same invocation and task on 75.

Each task is limited to 65,536 UTF-8 bytes before adding the harness's
instructions, leaving context space for instructions, tools and answers in
both Claude and Codex. With a task pair, the limit applies independently
to both decoded strings, including the possible fallback task. A longer
task is refused before launching a session. Exit 65 (`EX_DATAERR`) carries
one stderr line `agent-run: <role> item <item> task length <length> bytes exceeds limit <limit> bytes`.
The driver ends the step with that reason without retrying the task.

The flow budgets the continued task and the fresh task separately. Long
diagnostics and history entries are kept as read-only UTF-8 files in
`harness/state/task-inputs`. Their task references say what they contain.
When a history has too many entries to fit, a file holds the oldest entries
in order and the newest entries stay in the task. The review task retains its
oldest-review omission rule. Sealed text lives under
`task-inputs/conformance/holdout/` in the state directory. The hook bars
implementers from reading those files or recursively searching any parent
that can reach them.

For a missing or invalid answer the driver retries that step,
adding a sentence identifying the failure just before the
final `ITEM:` line. A missing or mismatched review findings file has a
separate retry budget and continues within the reviewer's session. See
[the review findings contract](review-findings.md#rewriting-a-review).

Workers can opt into cross-process continuation with `--session-file <path>`
(ADR-0153 and ADR-0154). Relative paths are resolved inside
`NASHI_RUN_DIR`. An absolute path must also stay inside that directory.
An absent file starts a fresh session. An existing file must be a regular
file containing one valid session id. The runner atomically saves the id
from a successful answer. Codex uses `codex exec resume` and Claude uses
`claude --resume`, sending only the new task. A refused or lost session,
exhausted context, or answer from a different session triggers a fresh
attempt, including when the session is lost during a
follow-up after a running command. Usage limits and external service errors
follow the usual error path.

The fix and area flows use one file per role for the implementer and the
probe author. Starting a new run clears both files. With `--task-pair`,
stdin is one JSON array of two nonblank strings, the continuation task and
the fresh task in that order. The runner sends the fresh task when the file
is absent or a saved session cannot be continued. The fresh task includes
the goal, the role's finding exchanges, the last review and the last judge
diagnostic available to that role. Without `--task-pair` the runner uses
the stdin task in either case.

With this option, stdout contains an object with `answer` and
`session_mode` (`continued` or `fresh`). After a fallback it also contains
`fresh_reason`. The mode and any fallback reason are also recorded in
`steps.jsonl`. Without the option, worker steps start fresh and stdout
contains the answer directly. Each step record has a one-based
`session_step` for its role and session. A fresh session starts at 1.
Continuations after a running command are part of the same step.

The Claude planner keeps its last successful session ID in the ignored
`harness/state/planner-session` file. Each invocation uses `claude -p`
with the usual flags, adds `--resume <id>` when there is a saved id, and
sends the new task on stdin. If Claude refuses the id, returns a result
from a different session, or exhausts the session's context, even after
work or during a continuation, the runner tries the same task once in a fresh
session within the same time cap. Context exhaustion clears the stored id
before the fresh attempt. An answer without a valid session id fails the
step. An answer with a valid id saves it atomically.
Usage limits, other API errors, the cap and signals leave the saved id
in place. If the fresh attempt hits a usage limit, the runner waits and
returns 75 so the caller can retry.

The planner records in `steps.jsonl` include `session_mode` with value
`resumed` or `fresh`. A fallback also records `fresh_reason`.
`harness/agent-run --show planner` prints the initial command it would
run, including any `--resume` argument, without launching Claude.

Each session leads its own process group. If its leader exits while
descendants are still running, the runner waits for them to exit,
including descendants in separate groups. It then resumes the recorded
Claude or Codex session with the observed process exit statuses and item worktree
state, and uses the continued answer. The runner also gives Codex one
continuation for a stopped rebase, merge, cherry-pick or revert that it
finds after a turn without live descendants. There are at most three
continuations in all, sharing the original six-hour cap. A required
continuation that cannot run or supply an answer fails the step.

### Processes a session leaves behind

Once the leader has exited, a command of `harness/long-run` is waited for
as above: a direct child of the runner whose tree holds the root checkout's
`harness/long_run_worker.py`. Every other descendant is waited for at most
ten minutes (`NASHI_AGENT_LEFTOVER_S` in seconds, 1 to 600). The runner
then ends them with SIGKILL and signals nothing that is not its
descendant. It continues the session once with their command lines, ages
and processor times and the state of the tree, so that a command cut short
can be put right, and takes that answer. What the continued session leaves
is bounded and ended the same way without a further continuation for it.
The continuation counts among the three, with `reason`
`leftover process`.

### Apps of `nashi run`

An app session left running is no command to wait for. Once the leader has
exited, the runner ends at once, with SIGKILL, each descendant that is an
app of `nashi run` that no command at work has started, with what the app
started. Such an app does not count for the ten minutes, its end continues
no session, and no prompt names it.

A descendant is an app when `NASHI_SESSION_DIRECTORY` in its environment
names a directory `.nashi/sessions/<id>` whose `pid` file holds its
process id, and it began no later than that file was written (0.1 seconds
are allowed for the two clocks), so that a reused number ends nothing.
`nashi run` writes beside `pid`, before it, the session record `starters`,
version 1: the JSON object `{"version": 1, "starters": [[pid, start], ...]}`
with the process id and the start time (field 22 of `/proc/<pid>/stat`) of
each process above it. Without a readable regular file of each name in
this form the process is no app here and is waited for as any other.

A command at work has started the app when one of the `starters` is a
running descendant of the runner, outside every app: a build or test that
drives its app keeps it, also after its `nashi run` has exited. While
`nashi run --wait` waits for the app, `timeout` and the worker of
`harness/long-run` above it only wait for it and are no such command; the
app is ended, `nashi run` and these wrappers end with it, and their exit
statuses, when they come within five seconds, are no result of a command.
A shell that is still above `nashi run` is a command at work, also with
`-c`: what it does next cannot be told from its process, and a shell with
nothing else to do has already become its command.

In `steps.jsonl`, `ended_processes` lists each process the runner ended,
at this bound, at the step cap, on a stop signal or as an app of `nashi run`,
with `command`, `age_seconds` and `processor_seconds`; an app and what it
started also have `"kind": "app"`. A command is cut to 1,000
characters. The record of a probe author or reviewer step holds
`sha256:` and the hash in place of a command that names a holdout probe
([check signature](check-signature.md)), and of every command when the
holdout names cannot be read.


### Usage limits

A session stopped by a limit of the plan, Claude's or Codex's, also one that was being continued,
is waited for and tried again as above. At each try the runner writes the reason to
`harness/state/usage-limit-<harness>`. While such a file is younger than 25 minutes the dispatcher
starts no item, reports `usage-limit-reached` and `usage-limit-over`, and shows the limit in
`tools/dispatch status`; runs go on as far as they need no session, and so does the nightly. The
file is removed by the first session of that harness that began after it was written and answered.
When no step is waiting it goes stale, and the next item to start finds out whether the limit holds.

On a stop signal or cap expiry the runner kills and reaps any remaining
session processes. In `steps.jsonl`, `continuations` lists the session id,
`reason`, and `seconds_waited` for each continuation. `descendant_waits`
lists each wait in seconds, including waits that end without a
continuation. The record includes `terminated_descendants: true` if
cleanup had to kill descendants, and `terminated_session: true` if it
killed the leader.

The driver keeps the worktree and checks protected paths after the runner
exits. For implementer sessions, it checks for a Git operation in progress
or an index lock before comparing paths. Either condition or a protected
change stops the run immediately. Two answer
failures at one step end the run stuck with the role and both causes.
`harness/tests/test_dispatch.py` exercises the runner and driver.

## Worker long commands

From the item worktree, use the absolute path to the root checkout's
`harness/long-run` printed before the task for every invocation. The
worker hook refuses direct calls to another copy and prints the replacement
command. The script loads its helpers alongside itself and stores run
files under the item's `.harness/long-run/`, including when the branch
predates the protocol. Tests started by `make test` or `make check` can
exercise the worktree's own script.

## Session transcript access (ADR-0195)

The pre-tool hooks deny access to the Claude projects directory and the Codex
session and archive directories for roles without holdout access. They cover
the default directories and those under `CLAUDE_CONFIG_DIR` and `CODEX_HOME`.
Restricted Claude roles cannot launch Monitor. The runner configures the same
path exclusions for Codex's permission profile, including commands the Codex
broker launches through long-run. When the human disables the Codex sandbox,
the hook still applies.
The runner and profiler read session records outside the worker tool boundary.

## Session broker protocol, version 1

The runner gives a Codex session a private Unix sequenced-packet socket in
`NASHI_LONG_RUN_SOCKET`. A `long-run start` sends one UTF-8 JSON packet of
at most 128 KiB containing `[cwd, name, command, ...args]` and receives one
packet containing `[exitStatus, stdout, stderr]`. The runner checks the
start against the session's hook and launches the worker as its own
descendant, using the configured workspace sandbox when enabled. A start
acknowledges only after publishing the worker's PID. Subsequent wait, show
and path commands read the worktree's run files directly. The step cap
includes these workers and the runner reaps them before continuing or
returning an answer. `harness/tests/test_long_run.py` exercises the exchange
through separate tool calls and verifies cleanup at the step deadline.

The runner also gives Claude probe-author sessions this socket, for discard requests only.
`NASHI_LONG_RUN_DIRECT=1` beside it has `long-run start` launch the worker itself, as in a
Claude implementer's session; the broker refuses a start from such a session.
In a worker session, a missing or unavailable socket stops the discard with a
diagnostic.

For `tools/conform --discard`, the socket accepts
`["discard-cache", "<Module>/<Area>/<name>"]` from the probe author of an item.
The reply has the same shape as a start reply. The broker runs the root
checkout's oracle daemon with the session's assigned worktree while the
calling comparator holds the oracle and conformance locks. The daemon
revalidates discard eligibility there and handles only the cache. The
comparator removes the source and quarantine line after the daemon confirms
completion. The request takes no command or path from the session.

`harness/agent-run --check-long-run` uses direct Codex shell tools and the
active sandbox setting. It requires a
successful start and a later completed wait in Codex's tool events, backed
by the run's files. While the implementer's definition does not name
`harness: codex` it starts no session and prints `works` with that reason.
On failure it reports socket ownership and mode and the
supervised launch's exit status or terminating signal, with its stderr.
Dispatcher preflight refuses a failed check and prints a warning for an
undetermined check.

## Codex resume check (ADR-0154)

`harness/agent-run --check-resume` runs two Codex implementer step processes
in a scratch Git directory under `.harness/`, using this checkout's hook,
the implementer's model and the active sandbox setting. The first task
gives Codex a random token to remember. The judge keeps its copy in memory.
The first step also asks for a fixed `pwd -P` command with a scratch
`workdir` through each available direct or nested shell interface. The hook
records the tool name, any namespace, the event and input field names, and
which fields carry the requested directory. The command writes its actual directory into a scratch file.
The verdict reports both observations for each sampled interface, alongside
the launch's code-mode settings. Codex CLI 0.177.1 exposes an independent
`code_mode_host` feature. With `--disable code_mode --disable code_mode_only`,
the local CLI's `features list` still reported `code_mode_host` enabled.
The resumed process also disables `code_mode_host` and repeats the samples.
The check verifies and reports the effective CLI values for both processes.
The verdict compares the observed tool identities and reports when there
is insufficient evidence to attribute nested dispatch to that feature.

Worker shell calls start with a literal absolute `cd -- <directory> &&`
so the hook can judge paths from the command's own directory. Use a single
command or an `&&` chain so a failed `cd` stops the call. Patches and
image reads use absolute paths. The fixed resume samples alone exercise the
tool's directory argument directly.

After the first process exits, the second step reads the session file and asks
for the token. The check prints one JSON line with `status` and `reason`.
It exits 0 for `works` when the second step reports `continued` and returns
the token, 1 for `fails` when the check observes a failure, and 75 for
`undetermined` when an external cause prevents a verdict.

The fix flow runs the item worktree's check at the long-run check points
when the branch changes `harness/agent-run` or `.claude/hooks/codex.py`.
Landing requires `works` for the commit sent to `harness/land` as specified
in `harness/item-result.md`.
