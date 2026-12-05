export const meta = {
  name: 'area-loop',
  description: 'Spec, probes, oracle, implement, adversarial review, fix, judge per API area (PROMPT.md 7.6)',
  whenToUse: 'For BACKLOG items of kind area. args: {milestone, shardDir, items: [{id, module, critical, reviewers, sampled, baseline}]} from tools/next-work. A result that reached the fixer carries outOfScope: the must-fix findings whose file lies outside the unit, reported and left unfixed (queue each as its own item). In an implementing area (baseline not true) the must-fix findings of the review whose file is a probe or a golden of the area go to the probe author and never only to the fixer, who may not edit probes, with the must-fix findings in the spec memo beside them, and so does every outOfScope point of the fixer whose file is a probe, a probe directory, or the golden of a probe of the area: the probe author answers them, the changed probes go to the oracle again, which also writes again every golden so named, the implementer runs once more on the new goldens, told nothing but that probes of the area changed, the reviewer reads the unit again, because nobody has reviewed what was committed since the review, and its findings go the same ways, and the fixer judges again, at most twice in one run (every result from then on carries probeReturns, and probeDeclined with what the probe author declined). A point for the probe author that is still open when one run has handed the unit back twice is listed in outOfScope and the gate judges the unit, and a point of the fixer in a probe or a golden that is not of the area is listed there and goes to no probe author. An item with baseline true is a baseline area (its module has no target in Package.swift, PROMPT_AMENDMENTS item 24): no implementer runs, the reviewer reads the spec memo and the probes, findings in probes go to the probe author and the changed probes to the oracle again, the oracle also writes again every golden with a must-fix finding (a must-fix finding in a golden that is not the golden of one probe of the area is a sendback), right after the oracle stage and before the review a helper runs the comparator on the area with its holdout and, when the two pass rates are more than 10 points apart, the probe author draws the holdout again as a sample of the behaviors the public set observes, told only that it is not one, and the changed probes go to the oracle again, at most twice in one run (every result from then on carries holdoutRedraws), the unit is merged through the baseline gate, and a result that reached the merge carries failingPublicProbes, the ids of the public probes that are FAIL or TRAP on Linux (list them in docs/known-gaps.md and queue them under the milestone that gives the module its target). Result statuses: merged; sendback (judged and failed, counts as a failure, and reverted: when the result has reverted false, harness/item revert is not known to have succeeded, the commits of the unit may still be in the shard, and the item must not run again until what revertProblem says has been done there); lost (an agent gave no usable answer, harness/oracle-request ended without an answer of the run job, or the implementer committed nothing and the unit holds no commit of an earlier stage or run for the reviewers to read: not judged, the item stays queued, while an implementer with nothing to commit in a unit that holds the memo, the probes, or the goldens does not end the run, which goes on to the review and to the gate); waiting-for-oracle (harness/oracle-request exited with status 6, the Mac cannot be reached: the item stays queued, and so does its job); holdout-gap (a baseline area only, ADR-0043: the comparator, run on the area with its holdout right after the oracle stage, still put the public and holdout pass rates more than 10 points apart after the probe author had drawn the holdout again as often as one run allows, or the author changed no probe when asked to, so the baseline gate would refuse the unit as it stands and no reviewer was launched. Not judged, not a failure, and nothing is recorded: the commits of the unit stay in the shard, the result carries holdoutRedraws, and the item runs again only as harness/CYCLE.md step 7 says, each run measuring again and drawing again within the same bound); judge-failing (an implementing area only, ADR-0049: the fixer relayed that the comparator, run on the area with its holdout as make conform HOLDOUT=1 runs it and after the last commit of the fixer, judged the area and exited with status 1, after the probe author had been given the findings in probes and the requests of the fixer for probes as often as one run allows or there were none to give, so harness/merge-request could only send the unit back and was not run. Not judged, not a failure, and nothing is recorded with tools/next-work: the commits of the unit stay in the shard and are not reverted, the result carries judgeExitStatus, probeReturns, findings, and outOfScope, and harness/merge-request is not run for the unit by hand. The item is launched again in a later cycle, each run continuing from those commits, and the implementer is told nothing of the result but the name of the area. Bound: two such results in a row for one item are not followed by a third run, the item goes to docs/stuck/<id>.md with a note in NOTES_FOR_HUMAN.md and is decided by PROMPT.md §3 with an ADR, and when that decision gives the unit up harness/item revert <id> is run in the shard before anything else is queued on its paths. A judge relayed with any status other than 0 or 1, or with none, did not judge the area, which is lost at the stage fix and not this status); oracle-refused (harness/oracle-request exited with status 2, 3, or 4, an answer of the run job that asking again does not change by itself: the request or the worktree cannot be used and the probe author did not repair it, ORACLE_ENV.json and the Mac disagree, or the run itself failed. Not judged, not a failure, and nothing is recorded: the commits of the unit stay in the shard, the result carries exitStatus and a reason that says what clears it, and the item must not run again until that has been done); refused (harness/merge-request refused the unit without judging it: its commits stay in the shard, it is not a failure and never recorded as merged, and running the workflow again does not clear it: follow harness/CYCLE.md step 7).',
  phases: [{ title: 'Spec and probes' }, { title: 'Oracle' }, { title: 'Implement' }, { title: 'Review' }, { title: 'Fix' }, { title: 'Judge' }],
}

const FABLE = 'claude-fable-5-2'
const OPUS = 'claude-opus-5-5'
const ROLES = {
  spec: { model: FABLE, agentType: 'nashi-spec-author' },
  probes: { model: OPUS, agentType: 'nashi-probe-author' },
  implementer: { model: OPUS, agentType: 'nashi-implementer' },
  implementerCritical: { model: OPUS, agentType: 'nashi-implementer-critical' },
  reviewer: { model: FABLE, agentType: 'nashi-reviewer' },
  adjudicator: { model: FABLE, agentType: 'nashi-adjudicator' },
  fixer: { model: OPUS, agentType: 'nashi-fixer' },
  fixerCritical: { model: OPUS, agentType: 'nashi-fixer-critical' },
  helper: { model: OPUS, agentType: 'nashi-helper' },
  helperCritical: { model: OPUS, agentType: 'nashi-helper-critical' },
  ruleAmend: { model: OPUS, agentType: 'nashi-rule-amend' },
}
// Every role but review, adjudication, and the spec author runs on Opus, critical path or not; the
// -critical roles stay roles of their own so that the record tells the two kinds of unit apart
// (PROMPT_AMENDMENTS items 34 and 36).
const implementerFor = critical => (critical ? ROLES.implementerCritical : ROLES.implementer)
const fixerFor = critical => (critical ? ROLES.fixerCritical : ROLES.fixer)
const helperFor = critical => (critical ? ROLES.helperCritical : ROLES.helper)

const read = sections => `First read \`CLAUDE.md\`, then read the designated sections: ${sections}. Also read \`PROMPT_AMENDMENTS.md\` and \`RULEBOOK.md\`.\n`
// All commits of one unit carry its Item trailer; review, merge, and revert select commits by it.
const where = unit => `Work only inside the shard worktree ${args.shardDir} (cd there first). Commit your files by explicit path. Write every commit message in the form of harness/commit-template.txt: a subject "[${args.milestone}][<module>] <summary>" of at most 72 characters, a blank line, a description of what changed and why wrapped at 72 columns, a blank line, and the trailer "Item: ${unit}"; pass it with \`git commit -F - -- <paths> <<'EOF'\`. The commit-msg hook rejects anything else.\n`

const WORK = {
  type: 'object',
  properties: { committed: { type: 'boolean' }, summary: { type: 'string' }, rootCause: { type: 'string' } },
  required: ['committed', 'summary'],
}
const FINDINGS = {
  type: 'object',
  properties: {
    findings: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          file: { type: 'string' },
          line: { type: 'integer' },
          kind: { type: 'string', description: 'short category, e.g. boundary-case, special-casing, silent-stub, spec-mismatch, edited-probe' },
          mustFix: { type: 'boolean' },
          problem: { type: 'string' },
          failingInput: { type: 'string' },
        },
        required: ['file', 'kind', 'mustFix', 'problem'],
      },
    },
  },
  required: ['findings'],
}
const VERDICT = {
  type: 'object',
  properties: {
    fixed: { type: 'integer' },
    declined: { type: 'array', items: { type: 'object', properties: { problem: { type: 'string' }, why: { type: 'string' } }, required: ['problem', 'why'] } },
    secondReviewerNewDefects: { type: 'integer', description: 'real must-fix defects that reviewer 2 reported and reviewer 1 did not' },
    outOfScope: {
      type: 'array',
      description: 'must-fix findings left unfixed because their file lies outside the unit; never dropped, never counted in fixed',
      items: { type: 'object', properties: { file: { type: 'string' }, problem: { type: 'string' }, needed: { type: 'string' } }, required: ['file', 'problem'] },
    },
  },
  required: ['fixed', 'declined', 'secondReviewerNewDefects', 'outOfScope'],
}
// What a helper relays of harness/merge-request --json: the command's own exit status, whether it
// printed a result at all, and the fields of that result.
const MERGE = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the number after "exit=" on the last line printed; -1 when there is no such line' },
    printedJson: { type: 'boolean', description: 'false when harness/merge-request printed no JSON object (it crashed, was killed, or rejected its arguments)' },
    merged: { type: 'boolean' },
    status: { type: 'string', enum: ['merged', 'sendback', 'lost'] },
    judged: { type: 'boolean' },
    reason: { type: 'string' },
    detail: { type: 'string' },
  },
  required: ['exitStatus', 'printedJson', 'merged', 'status', 'judged', 'reason'],
}
const mergeCommand = (unit, reviewerCount, area) => `harness/merge-request --item ${unit} --reviewers ${reviewerCount}${area ? ` --area ${area}` : ''} --json; echo "exit=$?"`
// A judge (harness/merge-request, tools/conform) can run past the 600 seconds an agent's foreground
// command gets (cycle 14: three units lost). longRun is the part of a helper's prompt that starts the
// command detached, waits for its exit in calls that each return, and then reads what it printed
// from files under .harness/, which git ignores. With unit it is a merge, which goes on and can merge
// after its helper is gone: step 1 then starts nothing when the run it finds merged the unit and the
// unit has no unmerged commit since, and that run is the one read (RULEBOOK R53).
function longRun(name, command, unit) {
  const dir = `${args.shardDir}/.harness/long/${name.replace(/[^A-Za-z0-9_.-]/g, '_')}`
  if (/['"$`\\\s]/.test(dir) || command.includes("'") || (unit !== undefined && !/^[A-Za-z0-9_.\/+-]+$/.test(unit))) {
    throw new Error(`the command or its directory cannot be quoted for a detached run: ${dir}: ${command}`)
  }
  const alive = `kill -0 "$(cat ${dir}/pid)" 2>/dev/null`
  const fresh = `mkdir -p ${dir} && : > ${dir}/pid && { setsid bash -c 'echo $$ > ${dir}/pid; ${command}' > ${dir}/out 2> ${dir}/err < /dev/null & } && timeout 10 bash -c 'until [ -s ${dir}/pid ]; do :; done' && echo "start=ok"`
  const merged = unit === undefined ? '' : `elif [ "$(tail -n 1 ${dir}/out 2>/dev/null)" = "exit=0" ]; then left="$(harness/item commits ${unit})" && if [ -n "$left" ]; then fresh; else echo "start=merged"; fi; `
  const start = `cd ${args.shardDir} && fresh() { ${fresh}; } && if [ -s ${dir}/pid ] && ${alive}; then echo "start=busy"; ${merged}else fresh; fi`
  const wait = `timeout 100 tail --pid="$(cat ${dir}/pid)" -f /dev/null; if ${alive}; then echo "state=running"; else echo "state=exited"; fi`
  const show = `cat ${dir}/out; cat ${dir}/err >&2`
  const found = unit === undefined ? '' : ' It prints "start=merged" when a run of this command that an earlier helper started has merged the unit and the unit has no unmerged commit since: nothing is started, that run is the command of this prompt, and steps 2 and 3 read it.'
  return `The command of this prompt is a judge that can take longer than the 600 seconds a foreground command gets, and a command cut off there has printed nothing you could relay. Never run it in the foreground. Wherever this prompt says to run it, do these three steps, each as one call, with the commands exactly as written.
Step 1, start it in the background:
${start}
It prints "start=ok", or "start=busy" when a run of this command that an earlier helper started is still going in this shard: repeat the command of step 2 until it prints "state=exited", then do step 1 again.${found} If step 1 prints none of these lines, answer as for a command that printed nothing.
Step 2, wait for its exit:
${wait}
Each call returns within 100 seconds. Repeat it for as long as it prints "state=running", however many calls that takes, and do not answer, start the command again, or stop it meanwhile.
Step 3, once step 2 has printed "state=exited", read what the command printed:
${show}
What step 3 prints is what the command printed, standard output and standard error apart, and it is what the rest of this prompt reads. The last line of its standard output is "exit=<status>" only when the command ran to its end; when that line is missing the command was killed, and you do not start it again.
`
}
const mergePrompt = (unit, command) => `${longRun(`merge-${unit}`, command, unit)}cd ${args.shardDir} and run: ${command}. Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line. If it printed a JSON object before that line, set printedJson to true and report merged, status, judged, reason, and detail exactly as that JSON printed them, changing and judging nothing. If it printed no JSON object, set printedJson to false, merged and judged to false, status to lost, and reason to what it printed instead. Do not edit anything and do not retry.`
// What harness/merge-request puts in front of every reason of a result no judge decided.
const NOT_JUDGED = 'not judged (lost): '
const refusal = merge => merge.status === 'lost' && merge.merged === false && merge.judged === false && typeof merge.reason === 'string' && merge.reason.startsWith(NOT_JUDGED)
// Only a printed result that agrees with itself and with the exit status of the command counts
// (harness/merge-request exits with 0 when it merged and with 1 when it did not). merged and
// sendback are the judges' verdicts; refused is merge-request's own refusal to judge; anything else
// is a failure of the machinery or a helper that relayed nothing usable, which is lost
// (PROMPT_AMENDMENTS item 17). Only what merge-request printed and exited with decides the outcome.
function outcomeOf(merge) {
  if (!merge || merge.printedJson !== true) return 'lost'
  if (merge.status === 'merged' && merge.merged === true && merge.judged === true && merge.exitStatus === 0) return 'merged'
  if (merge.status === 'sendback' && merge.merged === false && merge.judged === true && merge.exitStatus === 1) return 'sendback'
  if (refusal(merge) && merge.exitStatus === 1) return 'refused'
  return 'lost'
}
// The reason of a unit that is refused or lost at the merge stage. A lost one may still have been
// decided by the merge queue, which the reason says how to find out before the unit runs again.
function unmerged(merge) {
  const decided = '; the last line of harness/state/merge-log.jsonl for this item, if this run wrote one, holds what the merge queue decided'
  if (!merge) return { reason: `the merge helper gave no answer${decided}` }
  const exit = `exit status ${JSON.stringify(merge.exitStatus)}`
  let reason = merge.reason
  if (merge.printedJson !== true) reason = `harness/merge-request printed no result (${exit}): ${merge.reason}${decided}`
  else if (outcomeOf(merge) !== 'refused') reason = `the merge helper's report contradicts itself (merged ${merge.merged}, status ${merge.status}, judged ${merge.judged}, ${exit}): ${merge.reason}${decided}`
  return merge.detail ? { reason, detail: merge.detail } : { reason }
}
// What a helper relays of harness/item revert: the command's own exit status and what it printed.
const REVERT = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the number after "exit=" on the last line printed; -1 when there is no such line' },
    detail: { type: 'string' },
  },
  required: ['exitStatus'],
}
const revertPrompt = unit => `cd ${args.shardDir} and run: harness/item revert ${unit}; echo "exit=$?". Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line, and put everything else it printed in detail. Do not use any other git command, do not edit anything, and do not retry.`
// {reverted: true}, or {reverted: false, revertProblem} when the revert is not known to have
// succeeded: the unit's commits may then still be in the shard, where a later run of the same id
// would take them for its own. revertProblem says what clears that. For a revert that harness/item
// could not make it is not the same command again, which fails the same way.
function revertOutcome(unit, answer) {
  const command = `harness/item revert ${unit}`
  const until = `so the unit's commits may still be in the shard; do not run the item again until ${command}, run in the shard, has exited with status 0`
  const stuck = `as things are it stops at the same commit every time, after first reverting the reverts it already made, so first undo in the shard what is in the way of the commit it names (a later commit of another unit on the same lines, RULEBOOK R40, or uncommitted changes to the same files) and then run it once more`
  const once = `Run it once: after a revert that had succeeded it reverts that revert and makes it again, which leaves the same files; when it exits with status 1 and prints "could not revert", ${stuck}`
  if (!answer) return { reverted: false, revertProblem: `the helper that runs ${command} gave no answer, ${until}. ${once}` }
  if (answer.exitStatus !== 0) {
    const printed = typeof answer.detail === 'string' && answer.detail ? `. It printed: ${answer.detail}` : ''
    const next = answer.exitStatus === 1 ? `Do not simply run it again: ${stuck}` : once
    return { reverted: false, revertProblem: `${command} did not exit with status 0 (relayed: ${JSON.stringify(answer.exitStatus)}), ${until}. ${next}${printed}` }
  }
  return { reverted: true }
}
// What `harness/item commits <unit>` printed, relayed by a helper together with the command's own
// exit status, so that a failure of harness/item is never read as a unit without commits.
const COMMITS = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the number after "exit=" on the last line printed; -1 when there is no such line' },
    commits: { type: 'array', items: { type: 'string' }, description: 'the non-empty lines harness/item printed on standard output, exactly as printed, in order' },
    detail: { type: 'string' },
  },
  required: ['exitStatus', 'commits'],
}

// The unmerged commits of the shard that carry the unit's trailer: {commits, detail}, or {problem}
// with the reason of a lost unit when the list could not be had. when names the moment for the label.
async function commitsOf(unit, when, phase, critical) {
  const command = `harness/item commits ${unit}; echo "exit=$?"`
  const listed = await agent(
    `${read('PROMPT.md §4.5')}
cd ${args.shardDir} and run: ${command}. Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line. Set commits to the non-empty lines printed before that line on standard output, each exactly as printed and in order; an empty list when there are none. Put anything it printed on standard error in detail. Do not edit anything, do not commit, and do not retry.`,
    { label: `commits ${when} ${unit}`, phase, schema: COMMITS, ...helperFor(critical) })
  if (!listed) return { problem: { reason: `the helper that runs harness/item commits ${unit} (${when}) gave no answer` } }
  const detail = typeof listed.detail === 'string' && listed.detail ? { detail: listed.detail } : {}
  if (listed.exitStatus !== 0) {
    return { problem: { reason: `harness/item commits ${unit} (${when}) did not exit with status 0 (relayed: ${JSON.stringify(listed.exitStatus)}), so the commits of the unit are not known`, ...detail } }
  }
  const names = listed.commits
  if (!Array.isArray(names) || names.some(name => typeof name !== 'string' || !/^[0-9a-f]{40}$/.test(name)) || new Set(names).size !== names.length) {
    return { problem: { reason: `harness/item commits ${unit} (${when}) was relayed as something other than a list of distinct commit names`, ...detail } }
  }
  return { commits: names, ...detail }
}

// Reviewers are given harness/item diff and nothing else, so a unit without one is stopped before
// review: null when there is a diff to review, otherwise the stage and the reason of a lost unit
// (PROMPT_AMENDMENTS item 17). before is the unit's commits listed before the implementer ran. A
// reported commit counts only when the list holds one that before lacks, because other stages and
// earlier runs commit under the same trailer. An implementer with nothing to commit is not stopped
// when earlierWork says the commits the unit already held are an implementer's (left by a run that
// was lost or refused after its implementer): the reviewers then read those.
async function nothingToReview(unit, done, before, earlierWork, critical) {
  const reported = done.committed === true
  if (!reported) {
    const left = 'whatever it wrote is still uncommitted in the shard'
    if (before.length === 0) {
      return { stage: 'implement', reason: `the implementer reported that it committed nothing and the unit held no commit before it ran, so there is no diff to review; ${left}`, detail: done.summary }
    }
    if (!earlierWork) {
      return { stage: 'implement', reason: `the implementer reported that it committed nothing; the ${before.length} commits the unit held before it ran include those of the spec and oracle stages, which carry the same trailer, so they do not show an implementation to review; ${left}`, detail: done.summary }
    }
  }
  const after = await commitsOf(unit, 'after', 'Review', critical)
  const stage = 'commit-check'
  if (after.problem) return { stage, ...after.problem }
  const detail = after.detail ? { detail: after.detail } : {}
  if (after.commits.length === 0) {
    return { stage, reason: `harness/item diff ${unit} is empty: harness/item commits lists no unmerged commit of the shard with the trailer "Item: ${unit}"`, ...detail }
  }
  if (reported && !after.commits.some(name => !before.includes(name))) {
    return { stage, reason: `the implementer reported a commit, but harness/item commits ${unit} lists none that was not there before it ran, so the diff holds nothing of this implementer`, ...detail }
  }
  return null
}

// Adversarial review of the unit's own commits (headcount per PROMPT.md 4.4.2) and adjudication when
// two reviewers disagree. Returns {findings, reviews}, or null when an agent was lost. round is 0 for
// the review of a run and counts the reviews after it, which read what was committed since.
async function reviewUnit(unit, what, reviewerCount, round = 0) {
  const diff = `cd ${args.shardDir} && harness/item diff ${unit}`
  const reviewers = reviewerCount === 2 ? [1, 2] : [1]
  const again = round > 0 ? `-again${round}` : ''
  const since = round > 0 ? ' This unit was reviewed before in this run. Since then the probe author changed or added probes of the area in answer to that review or to the fixer, the oracle wrote their goldens, and the implementer ran once more, and nobody has reviewed those commits. Review the whole diff as it is now, and above all what is new in it: an implementation that answers the probes by a table of their inputs or a branch on them is a must-fix finding (§2.3 item 1), and so is a probe changed so that the implementation passes it and not so that it observes iOS (§2.3 item 3).' : ''
  const reviews = (await parallel(reviewers.map(n => () =>
    agent(
      `${read('PROMPT.md §2.3 and §4.4')}
Review the change for ${what}.${since} Obtain the diff with: ${diff}. Read only the diff and the files it touches. Assume this change is wrong, and enumerate bugs and §2.3 violations; a changed probe or golden, or a weakened check, is a must-fix finding. Name in every finding the file it is in, and for a probe that is missing the directory it belongs in (conformance/probes/<Module>/<Area>/). Do not fix anything.`,
      { label: `review${n}${again} ${unit}`, phase: 'Review', schema: FINDINGS, ...ROLES.reviewer })))).map(r => (r ? r.findings : null))
  if (reviews.length !== reviewers.length || reviews.some(r => r === null)) return null
  let findings = reviews.flat()
  if (reviews.length === 2 && reviews[0].some(f => f.mustFix) !== reviews[1].some(f => f.mustFix)) {
    const ruling = await agent(
      `${read('PROMPT.md §2.3 and §4.4')}
Two reviewers disagree about the change for ${what} (diff: ${diff}). Reviewer 1: ${JSON.stringify(reviews[0])}. Reviewer 2: ${JSON.stringify(reviews[1])}. Decide for each must-fix finding whether it is a real defect, and return all findings with mustFix set to your ruling.`,
      { label: `adjudicate${again} ${unit}`, phase: 'Review', schema: FINDINGS, ...ROLES.adjudicator })
    if (!ruling) return null
    findings = ruling.findings
  }
  return { findings, reviews }
}

// The merge queue is the judge: it replays only this unit's commits onto main, runs make check
// (and the conformance gate for an area), and fast-forwards main only if everything passes.
async function mergeUnit(unit, critical, reviewerCount, area, baseline) {
  const prompt = `${read('PROMPT.md §4.5')}
${mergePrompt(unit, baseline ? baselineMergeCommand(unit, reviewerCount, area) : mergeCommand(unit, reviewerCount, area))}`
  // A merge helper that gave no answer may have left harness/merge-request going, so a second one is
  // asked once: its step 1 waits for that run, reads it if it merged, and starts the command otherwise.
  const merge = (await agent(prompt, { label: `merge ${unit}`, phase: 'Judge', schema: MERGE, ...helperFor(critical) }))
    || (await agent(prompt, { label: `merge-again ${unit}`, phase: 'Judge', schema: MERGE, ...helperFor(critical) }))
  return merge
}

// A unit that did not reach main must not leak into other units of the shard. Returns what
// revertOutcome says of the revert, for the result of the unit.
async function revertUnit(unit, critical) {
  const answer = await agent(
    `${read('PROMPT.md §2.4')}
${revertPrompt(unit)}`,
    { label: `revert ${unit}`, phase: 'Judge', schema: REVERT, ...helperFor(critical) })
  return revertOutcome(unit, answer)
}

// Statuses: merged | sendback (judged and failed: reverted, next round gets 2 reviewers) | lost (an
// agent died, hit a limit, or relayed nothing usable: the item goes back on the queue without
// counting as a failure) | refused (harness/merge-request refused the unit without judging it: the
// commits stay in the shard, and the supervisor clears the cause and bounds the retries by
// harness/CYCLE.md step 7, because running this workflow again cannot) | waiting-for-oracle |
// oracle-refused (the run job answered with a status that asking again does not change: oracleStop).
// judge-failing (an implementing area whose fixer saw its own judge fail: not submitted, not reverted).
// A unit is reverted only when a judge failed it, and its result says whether the revert succeeded.
async function finish(unit, base, critical, reviewerCount, area, baseline) {
  const merge = await mergeUnit(unit, critical, reviewerCount, area, baseline)
  const outcome = outcomeOf(merge)
  if (outcome === 'merged') return { ...base, status: 'merged' }
  if (outcome === 'sendback') {
    const undone = await revertUnit(unit, critical)
    return { ...base, status: 'sendback', reason: merge.reason, detail: merge.detail, ...undone }
  }
  if (outcome === 'refused') return { ...base, status: 'refused', stage: 'merge', ...unmerged(merge) }
  return { ...base, status: 'lost', stage: 'merge', ...unmerged(merge) }
}

// What the reviews keep finding in new areas (cycles 11 and 14: behaviors that only a holdout probe
// observed, in all five areas of cycle 14), said to the probe author where it writes the probes.
const PROBE_RULES = ' Three rules of RULEBOOK.md decide whether the unit passes review, so check each before you commit. R59: every "Unspecified" item of the memo gets a public probe whose inputs make the answers the memo leaves open come out differently and which records the value that tells them apart, so that its golden settles the item. R60: every behavior a holdout probe observes is also observed by a public probe with other inputs, so that the holdout never holds the only answer to anything; go through the holdout probes one by one and name the public probe of each, and state in the memo only the holdout coverage the files show.'
const BASELINE_RULE = ' R61: in a baseline area the unit is the spec memo, the api-docs entries, the probes, and their goldens, and nothing under Sources/.'
// The memo and the probes of an area are two stages with two authors (PROMPT_AMENDMENTS item 27):
// the spec author writes the memo, the api-docs entries, and the declarations, and the probe author
// then writes the probes from them.
const SPEC = {
  type: 'object',
  properties: {
    specMemo: { type: 'string' },
    committed: { type: 'boolean' },
  },
  required: ['specMemo', 'committed'],
}
const PROBES = {
  type: 'object',
  properties: {
    publicProbeCount: { type: 'integer', description: 'the public probes of the area in the shard, those of an earlier run included' },
    holdoutProbeCount: { type: 'integer', description: 'the holdout probes of the area in the shard, those of an earlier run included' },
    committed: { type: 'boolean', description: 'true when every probe of the area in the shard is committed, by you or by an earlier run' },
  },
  required: ['publicProbeCount', 'holdoutProbeCount', 'committed'],
}
const MEMO_IS_NOT_YOURS = ' The memo is the spec author\'s: write the probes from it and from the documentation it cites, and do not change what it says of a behavior.'
const NO_PROBES = ' Write no probe and no compile probe: the probe author writes them from your memo in the next stage, so state in the memo nothing of which probe covers what.'
const ORACLE = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the number after "exit=" on the last line the last run of harness/oracle-request printed; -1 when there is no such line' },
    goldens: { type: 'integer' },
    quarantined: { type: 'array', items: { type: 'string' } },
    rejected: { type: 'array', items: { type: 'object', properties: { probe: { type: 'string' }, reason: { type: 'string' } }, required: ['probe', 'reason'] } },
    oracleReachable: { type: 'boolean', description: 'false only when that exit status is 6' },
    detail: { type: 'string' },
  },
  required: ['exitStatus', 'goldens', 'quarantined', 'rejected', 'oracleReachable'],
}
// The request for every probe of the area, of both sets. What has run with its present source in this
// environment is answered from the daemon's cache (PROMPT.md 4.5), so the command is the same for a
// first run, for a retry, and after probes were changed, and it writes every golden of the area
// again. The time limit is only a bound: while the Mac cannot be reached the request ends with
// status 6 after five minutes, whatever the limit (harness/oracle-request).
const oracleCommand = area => `harness/oracle-request --timeout 86400 --area ${area}; echo "exit=$?"`
// harness/oracle-request exits with 0 when every probe asked for has a golden and with 1 when one
// has none (quarantined, build error, crash, timeout): the oracle ran the probes. 6 is a Mac that
// cannot be reached, with the job left queued. 2, 3, and 4 are answers of the run job that asking
// again does not change by itself (oracle/README.md, "Exit statuses"), so they are not `lost`, which
// is retried without a limit (RULEBOOK R53): each stops the unit as oracle-refused with what clears
// it. Any other status, or none, is a request that was not answered: the machinery failed, or the
// agent did not wait for the exit line.
const ORACLE_UNREACHABLE = 6
const ORACLE_UNUSABLE = 2
const ORACLE_REFUSALS = new Map([
  [ORACLE_UNUSABLE, 'the request or the worktree cannot be used, and nothing was run (a probe file whose name is not <name>.swift, an entry that is not a regular file where one is needed, a probe of the same name in both sets). The detail names the entry. An entry among the probes of the area is the probe author\'s, who is asked to repair it each time the item runs; anything else the detail names must be put right in the shard before the item runs again, because the request is refused the same way until then'],
  [3, 'oracle/ORACLE_ENV.json of the shard and the Mac disagree, so the run stopped (PROMPT.md §7.2 item 6). Decide by the rules of PROMPT.md §3 and record the ADR; the request is refused the same way until the two agree, so the item must not run again before that'],
  [4, 'the run itself failed, a probe is `error`, or a screenshot could not be uploaded; the detail, and the result the request printed, say which. None of these outcomes is cached, so the item may run again once the cause named there is gone, and must not run again while it stands'],
])
const oracleAnswered = status => status === 0 || status === 1
const AGAIN = 'do not run it again'
const AGAIN_AFTER_REPAIR = `after status ${ORACLE_UNUSABLE} run it again once you have repaired an entry of the area that it named, and otherwise do not run it again`
const oraclePrompt = (area, again = AGAIN) => {
  const command = oracleCommand(area)
  return `${longRun(`oracle-${area}`, command)}cd ${args.shardDir} and run: ${command}. Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line. It asks the oracle for every probe of the area ${area}, public and holdout: a probe whose source has already run is answered from the cache and only what is new or changed runs on the Mac, which can take hours. While the command waits it keeps the oracle daemon running, so start no daemon, send no ping, and do not look into the queue. Before its exit line it prints the result as one JSON object; when that has a member "holdout_result", the full result with the probes of both sets is the file of that name below the root worktree. Exit status 0 means every probe has a golden, and 1 that some probe has none: its entry says whether it was quarantined or rejected (build error, crash, timeout) and holds the diagnostic. Exit status 6 means the Mac cannot be reached and the job stays queued: set oracleReachable to false then, and only then, and to true for every other status. For any status other than 0, 1, and 6, and when there is no exit line, put what the command printed, standard error included, in detail and report 0 goldens; ${again}.`
}
// The result that ends the unit when the oracle did not run the probes, or null. stage names the agent.
function oracleStop(oracle, base, stage) {
  if (oracle.exitStatus === ORACLE_UNREACHABLE) return { ...base, status: 'waiting-for-oracle' }
  const detail = typeof oracle.detail === 'string' && oracle.detail ? { detail: oracle.detail } : {}
  if (ORACLE_REFUSALS.has(oracle.exitStatus)) {
    return { ...base, status: 'oracle-refused', stage, exitStatus: oracle.exitStatus, reason: `harness/oracle-request exited with status ${oracle.exitStatus} for the probes of the area: ${ORACLE_REFUSALS.get(oracle.exitStatus)}`, ...detail }
  }
  if (!oracleAnswered(oracle.exitStatus)) {
    return { ...base, status: 'lost', stage, reason: `harness/oracle-request did not answer for the probes of the area (relayed exit status ${JSON.stringify(oracle.exitStatus)}; 0 to 4 are answers of the run job and 6 is a Mac that cannot be reached), so it is not known which probes have goldens; a request that is still going under .harness/long/ in the shard is waited for by the next run of the item`, ...detail }
  }
  if (oracle.oracleReachable !== true) {
    return { ...base, status: 'lost', stage, reason: `the agent reported that the oracle cannot be reached although harness/oracle-request exited with status ${oracle.exitStatus}, which is an answer of the oracle; only status 6 is a Mac that cannot be reached`, ...detail }
  }
  return null
}

// The goldens of an area are the oracle daemon's files under these two directories. Only commits are
// replayed onto main and only commits are in harness/item diff, so a golden left uncommitted is
// missing for the reviewer and for the gate, which then answers NO_GOLDEN (cycle 14).
const goldenStatus = area => `git status --porcelain --no-renames --untracked-files=all -- conformance/goldens/${area} conformance/goldens/_holdout/${area}; echo "exit=$?"`
// The paths of those goldens that a helper commits, one per line, then kept=<n> and exit=<status>.
// The daemon writes goldens and removes no golden but one: the holdout golden of a probe moved out
// of the holdout, once it has written the public golden of the same id (oracle/OracleHost/README.md,
// "What is written"). So a deleted golden is listed only when it is a holdout golden and the public
// golden of its id is a regular file that is new or changed in the same status, and both are then
// committed together, or that is committed and unchanged while the probe of that id is public (the
// run wrote the same bytes again, after a removal that failed or was cut off had left both
// committed); any other deletion is not the daemon's doing and is counted under kept. Renames are
// not detected, so a removal and the public golden that replaces it are two lines of their own.
const goldenCommits = area => `status=0; listed=$(git status --porcelain --no-renames --untracked-files=all -- conformance/goldens/${area} conformance/goldens/_holdout/${area}) || status=$?; kept=0; while IFS= read -r line; do test -n "$line" || continue; code=\${line:0:2}; path=\${line:3}; case "$code" in *D*) public=; probe=; held=; case "$path" in conformance/goldens/_holdout/${area}/*.json) rel=\${path#conformance/goldens/_holdout/}; public=conformance/goldens/$rel; probe=conformance/probes/\${rel%.json}.swift; held=conformance/holdout/\${rel%.json}.swift;; esac; if test -n "$public" && test -f "$public" && ! test -L "$public" && { printf '%s\\n' "$listed" | grep -q -x -F -e "?? $public" -e "A  $public" -e "AM $public" -e " M $public" -e "M  $public" -e "MM $public" || { test -f "$probe" && ! test -L "$probe" && ! test -e "$held" && ! test -L "$held" && git cat-file -e "HEAD:$public" 2>/dev/null && ! printf '%s\\n' "$listed" | cut -c4- | grep -q -x -F -e "$public"; }; }; then echo "$path"; else kept=$((kept + 1)); fi;; *) echo "$path";; esac; done <<< "$listed"; echo "kept=$kept"; echo "exit=$status"`
// The quarantine list is the daemon's file too (PROMPT.md 7.2 item 4, PROMPT_AMENDMENTS item 15), and
// one list for all areas. A request answered from the oracle's cache writes no golden and still
// leaves the lines of the probes it quarantined, and main judges a probe whose line was never
// committed NO_GOLDEN (cycle 51, ADR-0046: the third sendback of Foundation/RunLoop).
const QUARANTINE_LIST = 'conformance/quarantine.txt'
// The numbers of uncommitted lines of the list that are of the area (own) and that are not (other),
// against the list of HEAD, and whether a committed list is gone from the shard (missing). It prints
// numbers only, because the lines name probes of the holdout too (RULEBOOK R56).
const quarantineStatus = area => `status=0; tracked=$(git ls-tree --name-only HEAD -- ${QUARANTINE_LIST}) || status=$?; missing=0; if test -n "$tracked" && ! test -f ${QUARANTINE_LIST}; then missing=1; fi; changed=$({ test -z "$tracked" || git show HEAD:${QUARANTINE_LIST}; } | diff - ${QUARANTINE_LIST} 2>/dev/null | grep '^[<>] '); echo "own=$(printf '%s\\n' "$changed" | grep -c '^[<>] ${area}/')"; echo "other=$(printf '%s\\n' "$changed" | grep '^[<>] ' | grep -c -v '^[<>] ${area}/')"; echo "missing=$missing"; echo "exit=$status"`
const commitGoldens = area => `run: ${goldenCommits(area)}. It prints the paths of the goldens to commit, one per line, then a line kept= and a line exit=. When the number after exit= is not 0, commit nothing of it. Otherwise commit every path it prints before the line kept=, and no other, in one commit, by explicit path and exactly as it is in the shard: add them with \`git add -- <paths>\` (a deleted one too) and commit those paths. A deleted golden it prints is a holdout golden that the oracle daemon removed when it wrote the public golden of the same id, which it prints too unless that golden is already committed with the same content, and the two go in the same commit; a golden it counts under kept is deleted, and not by the daemon, so never commit it and never restore, edit, move, or delete it. Never edit, move, or delete a golden yourself`
const leftover = area => ` Before you answer, run in the shard: ${goldenStatus(area)}. It must print nothing before its last line: when it prints anything, ${commitGoldens(area)}. Then run that first command again: it must now print nothing before its last line. Then run: ${quarantineStatus(area)}. It counts the lines of ${QUARANTINE_LIST} that are not committed: own for those of the area ${area}, other for the rest. When own is above 0 and other and missing are 0, the oracle daemon appended lines for probes of this area, so commit that file by explicit path, exactly as the daemon left it and under the same trailer, whether or not there was a golden to commit (a probe answered from the oracle's cache as quarantined has a line there and no golden), and run it again: own must then be 0. When other is above 0, the list holds uncommitted lines of another area, which are another unit's: do not commit the list, with them or without, and leave it as it is. When missing is 1, the list is gone, which is not the daemon's doing: commit nothing of it. Never edit the list.`
const GOLDENS = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the number after "exit=" on the last line printed; -1 when there is no such line' },
    uncommitted: { type: 'integer', description: 'how many lines git status printed before that line' },
    detail: { type: 'string' },
  },
  required: ['exitStatus', 'uncommitted'],
}

// Checks with git status that no golden of the area is uncommitted: null, or the result of a lost
// unit. What it finds uncommitted a helper commits once, and the check runs again. The result holds
// the count and never what git status listed, because the paths name holdout probes (RULEBOOK R56).
async function goldensCommitted(area, base, critical, when) {
  const command = goldenStatus(area)
  const stage = 'golden-check'
  const lost = reason => ({ ...base, status: 'lost', stage, ...reason })
  const ask = round => agent(
    `${read('PROMPT.md §4.5')}
cd ${args.shardDir} and run: ${command}. Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line. Set uncommitted to the number of lines it printed before that line on standard output: each is one golden of the area ${area} that is modified, deleted, or untracked. Report no path and no name of a file. Put anything it printed on standard error in detail. Do not edit anything, do not commit, and do not retry.`,
    { label: `goldens ${when}${round} ${area}`, phase: 'Oracle', schema: GOLDENS, ...helperFor(critical) })
  const usable = answer => {
    if (!answer) return { problem: { reason: `the helper that runs ${command} (${when}) gave no answer, so it is not known whether every golden of ${area} is committed` } }
    const detail = typeof answer.detail === 'string' && answer.detail ? { detail: answer.detail } : {}
    if (answer.exitStatus !== 0) return { problem: { reason: `${command} (${when}) did not exit with status 0 (relayed: ${JSON.stringify(answer.exitStatus)}), so it is not known whether every golden of ${area} is committed`, ...detail } }
    if (!Number.isInteger(answer.uncommitted) || answer.uncommitted < 0) return { problem: { reason: `the number of uncommitted goldens of ${area} (${when}) was relayed as something other than a count`, ...detail } }
    return { uncommitted: answer.uncommitted }
  }
  const first = usable(await ask(''))
  if (first.problem) return lost(first.problem)
  if (first.uncommitted === 0) return null
  const committed = await agent(
    `${read('PROMPT.md §2.3 and §4.5')}${where(area)}
The oracle daemon wrote goldens of the area ${area} that nobody committed, so the reviewer and the merge queue would not see them. Then ${commitGoldens(area)}, and commit nothing else. Then run ${command} again and say in summary only how many lines it printed before its last line: no path and no name of a file.`,
    { label: `golden-commit ${when} ${area}`, phase: 'Oracle', schema: WORK, ...helperFor(critical) })
  if (!committed) return lost({ reason: `${first.uncommitted} goldens of ${area} are uncommitted in the shard (${when}) and the helper that commits them gave no answer` })
  const second = usable(await ask(' again'))
  if (second.problem) return lost(second.problem)
  if (second.uncommitted === 0) return null
  return lost({ reason: `${second.uncommitted} goldens of ${area} are still uncommitted in the shard (${when}) after a helper was told to commit them, so the reviewer and the gate would judge the unit without them; commit what ${command.split(';')[0]} lists there, unchanged, before the item runs again, except a deleted golden, which is committed only as the holdout golden that the oracle daemon removed together with the public golden of the same id that it wrote, and is otherwise not the daemon's doing, so its cause has to be found and put right there first` })
}

// The commits commitsOf lists that change a file other than the quarantine list, in the same form.
// A commit of the daemon's quarantine lines carries the unit's trailer and holds nothing an author
// wrote, whichever run made it, so it is no memo and no earlier work to continue from (RULEBOOK R53).
async function authoredCommitsOf(unit, when, critical) {
  const command = `names=$(harness/item commits ${unit}); status=$?; for name in $names; do git diff-tree --root --no-commit-id --name-only -r "$name" | grep -q -v -x -F ${QUARANTINE_LIST} && echo "$name"; done; echo "exit=$status"`
  const what = `the commits of ${unit} that change a file other than ${QUARANTINE_LIST}`
  const listed = await agent(
    `${read('PROMPT.md §4.5')}
cd ${args.shardDir} and run: ${command}. Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line. Set commits to the non-empty lines printed before that line on standard output, each exactly as printed and in order; an empty list when there are none. Put anything it printed on standard error in detail. Do not edit anything, do not commit, and do not retry.`,
    { label: `commits ${when} ${unit}`, phase: 'Spec and probes', schema: COMMITS, ...helperFor(critical) })
  if (!listed) return { problem: { reason: `the helper that lists ${what} (${when}) gave no answer` } }
  const detail = typeof listed.detail === 'string' && listed.detail ? { detail: listed.detail } : {}
  if (listed.exitStatus !== 0) {
    return { problem: { reason: `harness/item commits ${unit} (${when}) did not exit with status 0 (relayed: ${JSON.stringify(listed.exitStatus)}), so ${what} are not known`, ...detail } }
  }
  const names = listed.commits
  if (!Array.isArray(names) || names.some(name => typeof name !== 'string' || !/^[0-9a-f]{40}$/.test(name)) || new Set(names).size !== names.length) {
    return { problem: { reason: `${what} (${when}) were relayed as something other than a list of distinct commit names`, ...detail } }
  }
  return { commits: names, ...detail }
}

// What the quarantine command printed, relayed as numbers and never as lines of the list.
const QUARANTINE = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the number after "exit=" on the last line printed; -1 when there is no such line' },
    own: { type: 'integer', description: 'the number after "own="; -1 when there is no such line' },
    other: { type: 'integer', description: 'the number after "other="; -1 when there is no such line' },
    missing: { type: 'integer', description: 'the number after "missing="; -1 when there is no such line' },
    detail: { type: 'string' },
  },
  required: ['exitStatus', 'own', 'other', 'missing'],
}

// The lines of this area that the daemon wrote to the quarantine list are committed under the trailer
// of the unit that is running: null, or the result of a lost unit. It is checked when a run starts,
// because an earlier run may have stopped between the daemon's write and its commit (RULEBOOK R53),
// and after every oracle stage, whatever the agent of the stage answered about its commits (R33).
// Lines of another area are that area's unit's to commit: a unit is replayed and reverted by its own
// commits alone (R40), so the file is committed only while every uncommitted line is of this area.
// A list that holds uncommitted lines of both cannot be committed in part by an agent, and one that
// is missing is not the daemon's doing: nothing is committed and the unit is lost.
async function quarantineCommitted(area, base, critical, when) {
  const command = quarantineStatus(area)
  const stage = 'quarantine-check'
  const lost = reason => ({ ...base, status: 'lost', stage, ...reason })
  const gate = `the gate on main would judge the probes of ${area} that the oracle daemon quarantined NO_GOLDEN`
  const ask = round => agent(
    `${read('PROMPT.md §4.5')}
cd ${args.shardDir} and run: ${command}. It prints four lines, each a name, "=", and a number. Set exitStatus to the number after "exit=", own to the number after "own=", other to the number after "other=", and missing to the number after "missing=", each -1 when there is no such line. own is the number of lines of ${QUARANTINE_LIST} that belong to the area ${area} and are not committed, other the number of its other lines that are not committed, and missing is 1 when the list is committed and no longer in the shard. Report no line of the list and no name of a probe. Put anything it printed on standard error in detail. Do not edit anything, do not commit, and do not retry.`,
    { label: `quarantine ${when}${round} ${area}`, phase: 'Oracle', schema: QUARANTINE, ...helperFor(critical) })
  const usable = answer => {
    const unknown = `so it is not known whether the lines of ${area} in ${QUARANTINE_LIST} are committed as the oracle daemon left them`
    if (!answer) return { problem: { reason: `the helper that runs the check of ${QUARANTINE_LIST} (${when}) gave no answer, ${unknown}` } }
    const detail = typeof answer.detail === 'string' && answer.detail ? { detail: answer.detail } : {}
    if (answer.exitStatus !== 0) return { problem: { reason: `the check of ${QUARANTINE_LIST} (${when}) did not exit with status 0 (relayed: ${JSON.stringify(answer.exitStatus)}), ${unknown}`, ...detail } }
    const count = n => Number.isInteger(n) && n >= 0
    if (!count(answer.own) || !count(answer.other) || (answer.missing !== 0 && answer.missing !== 1)) {
      return { problem: { reason: `the uncommitted lines of ${QUARANTINE_LIST} (${when}) were relayed as something other than counts, ${unknown}`, ...detail } }
    }
    if (answer.missing === 1) return { problem: { reason: `${QUARANTINE_LIST} is committed and missing in the shard (${when}), which is not the oracle daemon's doing, so nobody commits its removal; restore it there before the item runs again` } }
    return { own: answer.own, other: answer.other }
  }
  const mixed = found => lost({ reason: `${QUARANTINE_LIST} holds ${found.own} uncommitted lines of ${area} and ${found.other} uncommitted lines that are not of ${area} in the shard (${when}); the list is one file that no agent edits, a commit of it under the trailer "Item: ${area}" would carry the other lines into this unit, and they would reach main and be reverted with it and not with their own, so nothing was committed and ${gate}; the lines have to be committed apart, each area's under its own unit's trailer, before the item runs again` })
  const first = usable(await ask(''))
  if (first.problem) return lost(first.problem)
  if (first.own === 0) return null
  if (first.other > 0) return mixed(first)
  const committed = await agent(
    `${read('PROMPT.md §2.3 and §4.5')}${where(area)}
The oracle daemon appended lines for probes of the area ${area} to the quarantine list ${QUARANTINE_LIST} in the shard and nobody committed them, so ${gate} (PROMPT.md §7.2 item 4). Run: ${command}. Only when it prints "missing=0", "other=0", and a number above 0 after "own=", commit the file by explicit path and exactly as it is in the shard: \`git add -- ${QUARANTINE_LIST}\` and commit that one path. When it prints a number above 0 after "other=", the list also holds uncommitted lines that are not of this area, which belong to another unit: commit nothing and say so in summary. When it prints "missing=1", the list is gone, which is not the daemon's doing: commit nothing and say so in summary. Never edit the list (PROMPT_AMENDMENTS item 15), and commit nothing else. Then run the command again and say in summary only the four lines it printed: no line of the list and no name of a probe.`,
    { label: `quarantine-commit ${when} ${area}`, phase: 'Oracle', schema: WORK, ...helperFor(critical) })
  if (!committed) return lost({ reason: `${QUARANTINE_LIST} holds ${first.own} uncommitted lines of ${area} in the shard (${when}) and the helper that commits it gave no answer` })
  const second = usable(await ask(' again'))
  if (second.problem) return lost(second.problem)
  if (second.own === 0) return null
  if (second.other > 0) return mixed(second)
  return lost({ reason: `${QUARANTINE_LIST} still holds ${second.own} uncommitted lines of ${area} in the shard (${when}) after a helper was told to commit it, so ${gate}; commit it there, exactly as the daemon left it and under the trailer "Item: ${area}", before the item runs again` })
}

// The oracle stage: {oracle} with the final counts, or {stop} with the result that ends the unit.
// which names the probes to register; labels names the two agents, so that a second pass after the
// review is told from the first.
// The request runs detached and is waited for in calls that each return (longRun): in cycles 25 to 27
// the helper ran it as a background task of its own session, answered before it had ended that the
// oracle could not be reached, and the task and with it the request ended with that answer.
async function oracleStage(area, base, critical, which, labels) {
  const lost = stage => ({ ...base, status: 'lost', stage })
  let oracle = await agent(
    `${read('PROMPT.md §7.2')}${where(area)}
Register ${which} with harness/oracle-request and wait until the goldens are available, however long that takes.
${oraclePrompt(area)} Commit the goldens the oracle daemon wrote, without changing them, and ${QUARANTINE_LIST} when the daemon appended lines of this area to it, as told below.${leftover(area)} Report how many goldens were produced, which probes were quarantined, and which were rejected (build error, crash, timeout) with the diagnostic for each.`,
    { label: `${labels.oracle} ${area}`, phase: 'Oracle', schema: ORACLE, ...helperFor(critical) })
  if (!oracle) return { stop: lost(labels.oracle) }
  let stop = oracleStop(oracle, base, labels.oracle)
  // Status 2 is the one refusal a probe of the area can cause (a name, an entry that is no file, a
  // probe in both sets), and the probe author is the only one who repairs a probe.
  const unusable = oracle.exitStatus === ORACLE_UNUSABLE
  if (stop && !unusable) return { stop }
  if (unusable || oracle.rejected.length > 0) {
    const task = unusable
      ? `harness/oracle-request refused the request for the probes of the area ${area} with exit status ${ORACLE_UNUSABLE}: the request or the worktree cannot be used, and nothing was run (oracle/README.md, "Exit statuses"). What it printed, as the helper relayed it: ${JSON.stringify(typeof oracle.detail === 'string' ? oracle.detail : '')}. When that is empty or does not name an entry, run the request once to read what it prints. When the entry it names lies in conformance/probes/${area} or conformance/holdout/${area} (a file whose name is not <name>.swift with a name of letters, digits, and underscores, an entry that is not a regular file, a probe of the same name in both sets), repair or discard that entry; when it lies anywhere else, change nothing, because it is not yours to repair, and report exit status ${ORACLE_UNUSABLE} with what the request printed in detail. After a repair run the request; if the oracle then rejects probes (a build error means the API name or type in the probe is wrong; a crash or timeout is an error in the probe), fix each probe (and api-docs if a signature was wrong) or discard it, and resubmit with harness/oracle-request until every remaining probe has a golden or is quarantined.`
      : `The oracle rejected these probes of the area ${area}: ${JSON.stringify(oracle.rejected)}. A build error means the API name or type in the probe is wrong; a crash or timeout is an error in the probe. Fix each probe (and api-docs if a signature was wrong) or discard it, and resubmit with harness/oracle-request until every remaining probe has a golden or is quarantined.`
    oracle = await agent(
      `${read('PROMPT.md §7.1, §7.2, and §7.5–7.6')}${where(area)}
${task}
${oraclePrompt(area, unusable ? AGAIN_AFTER_REPAIR : AGAIN)} Commit the probes and the goldens the oracle daemon wrote, never changing a golden, and ${QUARANTINE_LIST} when the daemon appended lines of this area to it, as told below.${leftover(area)} Report the final counts and the exit status of the last run; list under rejected only probes you could not repair and therefore deleted.`,
      { label: `${labels.fix} ${area}`, phase: 'Oracle', schema: ORACLE, ...ROLES.probes })
    if (!oracle) return { stop: lost(labels.fix) }
    stop = oracleStop(oracle, base, labels.fix)
    if (stop) return { stop }
  }
  const list = await quarantineCommitted(area, base, critical, labels.oracle)
  if (list) return { stop: list }
  return { oracle }
}

// ---- Baseline areas (PROMPT_AMENDMENTS item 24, ADR-0018) ----
// Before the module of an area has a target in Package.swift, `import <Module>` in a probe is the
// toolchain's module and nothing under Sources/ can change what the probe observes. The unit of such
// an area is the spec memo, the api-docs entries, the probes, and their goldens: no implementer
// runs, the reviewer reads the memo and the probes, and the merge queue judges it with the baseline
// gate, which lets a probe that is FAIL or TRAP on Linux through as what it is.

// The same command with --baseline, which harness/merge-request passes on to the gate.
function baselineMergeCommand(unit, reviewerCount, area) {
  const plain = mergeCommand(unit, reviewerCount, area)
  const command = plain.replace(' --json;', ' --baseline --json;')
  if (!area || command === plain) throw new Error('the baseline gate needs an area and the merge command its --json')
  return command
}

// What a helper relays of a plain tools/conform run over the area with its holdout: how many probes
// each set has and how many of them lack a golden. Counts only; nothing else of the holdout.
const STATE = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the number after "exit=" on the last line printed; -1 when there is no such line' },
    printedJson: { type: 'boolean', description: 'false when tools/conform printed no JSON object' },
    publicProbes: { type: 'integer' },
    holdoutProbes: { type: 'integer' },
    publicWithoutGolden: { type: 'integer' },
    holdoutWithoutGolden: { type: 'integer' },
    detail: { type: 'string' },
  },
  required: ['exitStatus', 'printedJson', 'publicProbes', 'holdoutProbes', 'publicWithoutGolden', 'holdoutWithoutGolden'],
}
const stateCommand = area => `tools/conform --holdout --no-write --json --filter ${area}; echo "exit=$?"`
// tools/conform exits with 0 or 1 when it judged (everything passes, or something does not) and
// with 2 or 3 when the request, the tree, or the run itself failed, which is a verdict on no probe.
const judgedExit = status => status === 0 || status === 1
const count = value => Number.isInteger(value) && value >= 0

// What an earlier run of the unit left in the shard: {state}, or {problem} with the reason of a
// lost unit when it could not be had (RULEBOOK R53: a retry continues from what is there).
async function stateOf(area, critical) {
  const command = stateCommand(area)
  const answer = await agent(
    `${read('PROMPT.md §7.3')}
${longRun(`state-${area}`, command)}cd ${args.shardDir} and run: ${command}. Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line. If it printed a JSON object before that line, set printedJson to true and take four counts from the member "${area}" of its member "areas": publicProbes is public.total, publicWithoutGolden is public.no_golden, holdoutProbes is holdout.total, and holdoutWithoutGolden is holdout.no_golden; a member that is not there counts as 0 (an area without probes has no entry). Report nothing else of the holdout. If it printed no JSON object, set printedJson to false and every count to 0, and put what it printed in detail. Do not edit anything, do not commit, and do not retry.`,
    { label: `state ${area}`, phase: 'Spec and probes', schema: STATE, ...helperFor(critical) })
  if (!answer) return { problem: { reason: `the helper that runs ${command} gave no answer, so what the earlier run of the unit left is not known` } }
  const detail = typeof answer.detail === 'string' && answer.detail ? { detail: answer.detail } : {}
  if (answer.printedJson !== true || !judgedExit(answer.exitStatus)) {
    return { problem: { reason: `tools/conform did not judge the area ${area} (relayed exit status ${JSON.stringify(answer.exitStatus)}), so what the earlier run of the unit left is not known`, ...detail } }
  }
  const counts = [answer.publicProbes, answer.holdoutProbes, answer.publicWithoutGolden, answer.holdoutWithoutGolden]
  if (!counts.every(count) || answer.publicWithoutGolden > answer.publicProbes || answer.holdoutWithoutGolden > answer.holdoutProbes) {
    return { problem: { reason: `the counts of the area ${area} were relayed as something other than counts of probes`, ...detail } }
  }
  return { state: { publicProbes: answer.publicProbes, holdoutProbes: answer.holdoutProbes, withoutGolden: answer.publicWithoutGolden + answer.holdoutWithoutGolden } }
}

// What the probe author reports of the findings in probes and goldens.
const PROBE_FIX = {
  type: 'object',
  properties: {
    fixed: { type: 'integer' },
    declined: { type: 'array', items: { type: 'object', properties: { problem: { type: 'string' }, why: { type: 'string' } }, required: ['problem', 'why'] } },
    changedProbes: { type: 'array', items: { type: 'string' }, description: 'the id <Module>/<Area>/<name> of every probe whose source was changed or added' },
    committed: { type: 'boolean' },
  },
  required: ['fixed', 'declined', 'changedProbes', 'committed'],
}
// A finding in a probe or a golden is never the fixer's (PROMPT_AMENDMENTS item 15).
const inProbes = finding => typeof finding.file === 'string' && /(^|\/)conformance\/(probes|holdout|goldens)\//.test(finding.file)
// The probe whose golden a finding is in: {id}, or {} when the file is not the golden of one probe of
// the area (the oracle keeps a public golden under conformance/goldens/<id>.json and a holdout one
// under conformance/goldens/_holdout/<id>.json).
const inGoldens = finding => typeof finding.file === 'string' && /(^|\/)conformance\/goldens\//.test(finding.file)
function goldenProbe(finding, area) {
  const below = finding.file.replace(/^(.*\/)?conformance\/goldens\/(_holdout\/)?/, '')
  const name = below.startsWith(`${area}/`) && below.endsWith('.json') ? below.slice(area.length + 1, -'.json'.length) : ''
  return /^[A-Za-z0-9_]+$/.test(name) ? { id: `${area}/${name}` } : {}
}

// What a helper relays of a plain tools/conform run over the public probes of the area.
const FAILING = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the number after "exit=" on the last line printed; -1 when there is no such line' },
    failing: { type: 'array', items: { type: 'string' }, description: 'the probe ids of the lines that start with FAIL or TRAP, exactly as printed, in order' },
    detail: { type: 'string' },
  },
  required: ['exitStatus', 'failing'],
}
const failingCommand = area => `tools/conform --no-write --filter ${area}; echo "exit=$?"`

// The public probes of the area that are FAIL or TRAP on Linux: {failing}, or {problem} with the
// reason of a lost unit. The holdout is not run: the result of the unit names public probes only.
async function failingProbes(area, critical) {
  const command = failingCommand(area)
  const answer = await agent(
    `${read('PROMPT.md §7.3')}
${longRun(`failing-${area}`, command)}cd ${args.shardDir} and run: ${command}. Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line. Set failing to the probe ids of the lines of standard output that start, at the first column, with "FAIL " or "TRAP ": the id is the rest of such a line, exactly as printed and in order; an empty list when there is no such line. Lines that start with anything else, the indented lines among them, are not listed. Put the last line that starts with "conform:" in detail. Do not edit anything, do not commit, and do not retry.`,
    { label: `failing ${area}`, phase: 'Judge', schema: FAILING, ...helperFor(critical) })
  if (!answer) return { problem: { reason: `the helper that runs ${command} gave no answer, so the public probes that fail on Linux are not known` } }
  const detail = typeof answer.detail === 'string' && answer.detail ? { detail: answer.detail } : {}
  if (!judgedExit(answer.exitStatus)) {
    return { problem: { reason: `tools/conform did not judge the public probes of ${area} (relayed exit status ${JSON.stringify(answer.exitStatus)}), so the ones that fail on Linux are not known`, ...detail } }
  }
  const ids = answer.failing
  const named = id => typeof id === 'string' && id.startsWith(`${area}/`) && /^[A-Za-z0-9_]+$/.test(id.slice(area.length + 1))
  if (!Array.isArray(ids) || !ids.every(named) || new Set(ids).size !== ids.length) {
    return { problem: { reason: `the public probes of ${area} that fail on Linux were relayed as something other than a list of distinct probe ids of the area`, ...detail } }
  }
  if (answer.exitStatus === 0 && ids.length > 0) {
    return { problem: { reason: `tools/conform was relayed as exiting with status 0, which says that every public probe of ${area} passes, together with ${ids.length} failing probes`, ...detail } }
  }
  return { failing: ids }
}

// ---- The holdout gap of a baseline area (ADR-0043) ----
// The baseline gate closes when the public and holdout pass rates differ by more than 10 points
// (PROMPT_AMENDMENTS item 24). No implementation exists that could have been fitted to the public
// set, so such a gap says that the holdout is not a sample of what the public set observes, and it
// is measured here, after the oracle stage and before the review, where drawing the holdout again
// costs one stage. The gate itself is unchanged and judges the unit at the end.
const GAP_POINTS = 10
// How often one run hands the holdout back to the probe author.
const GAP_REDRAWS = 2
// What a helper relays of the comparator's run over the area with its holdout: the counts its two
// pass rates are made of, and whether the comparator itself listed the area as over the limit.
const GAP = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the number after "exit=" on the last line printed; -1 when there is no such line' },
    printedJson: { type: 'boolean', description: 'false when tools/conform printed no JSON object' },
    publicProbes: { type: 'integer' },
    publicQuarantined: { type: 'integer' },
    publicPassing: { type: 'integer' },
    holdoutProbes: { type: 'integer' },
    holdoutQuarantined: { type: 'integer' },
    holdoutPassing: { type: 'integer' },
    overLimit: { type: 'boolean', description: 'true when the member "overfit" of the JSON object holds the area' },
    detail: { type: 'string' },
  },
  required: ['exitStatus', 'printedJson', 'publicProbes', 'publicQuarantined', 'publicPassing', 'holdoutProbes', 'holdoutQuarantined', 'holdoutPassing', 'overLimit'],
}
const gapCommand = area => stateCommand(area)

// Whether the comparator puts the two pass rates of the area more than GAP_POINTS apart: {over}, or
// {problem} with the reason of a lost unit. The comparator decides (its member "overfit"); the
// counts are relayed beside it as printed, and an answer in which the two disagree is no measure.
// No reason holds a count of the holdout (RULEBOOK R56).
async function holdoutGap(area, critical, round) {
  const command = gapCommand(area)
  const answer = await agent(
    `${read('PROMPT.md §7.3 and §7.4')}
${longRun(`gap-${area}`, command)}cd ${args.shardDir} and run: ${command}. Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line. If it printed a JSON object before that line, set printedJson to true and take six counts from the member "${area}" of its member "areas", exactly as printed: publicProbes is public.total, publicQuarantined is public.quarantined, publicPassing is public.pass, holdoutProbes is holdout.total, holdoutQuarantined is holdout.quarantined, and holdoutPassing is holdout.pass; a member that is not there counts as 0. Set overLimit to true when the list that is its member "overfit" holds "${area}", and to false otherwise. Compute nothing yourself and report nothing else of the holdout. If it printed no JSON object, set printedJson to false, every count to 0, and overLimit to false, and put what it printed in detail. Do not edit anything, do not commit, and do not retry.`,
    { label: `gap${round} ${area}`, phase: 'Oracle', schema: GAP, ...helperFor(critical) })
  if (!answer) return { problem: { reason: `the helper that runs ${command} gave no answer, so it is not known whether the public and holdout pass rates of ${area} are within ${GAP_POINTS} points` } }
  const detail = typeof answer.detail === 'string' && answer.detail ? { detail: answer.detail } : {}
  if (answer.printedJson !== true || !judgedExit(answer.exitStatus)) {
    return { problem: { reason: `tools/conform did not judge the area ${area} with its holdout (relayed exit status ${JSON.stringify(answer.exitStatus)}), so it is not known whether its public and holdout pass rates are within ${GAP_POINTS} points`, ...detail } }
  }
  const sets = [[answer.publicProbes, answer.publicQuarantined, answer.publicPassing], [answer.holdoutProbes, answer.holdoutQuarantined, answer.holdoutPassing]]
  if (!sets.every(set => set.every(count) && set[1] + set[2] <= set[0])) {
    return { problem: { reason: `the counts behind the pass rates of the area ${area} were relayed as something other than counts of probes`, ...detail } }
  }
  if (typeof answer.overLimit !== 'boolean') {
    return { problem: { reason: `whether tools/conform lists the area ${area} as over the limit was relayed as something other than true or false`, ...detail } }
  }
  // The rate of a set is taken over its probes that are not quarantined, and a set without one has
  // no rate: the comparator then reports no gap, and the gate closes on that set by itself.
  const [n1, n2] = sets.map(set => set[0] - set[1])
  const apart = n1 > 0 && n2 > 0 && Math.abs(sets[0][2] * n2 - sets[1][2] * n1) * 100 > GAP_POINTS * n1 * n2
  if (apart !== answer.overLimit) {
    return { problem: { reason: `the relayed counts of the area ${area} and the relayed answer of tools/conform to whether its pass rates are more than ${GAP_POINTS} points apart contradict each other, so the gap is not known`, ...detail } }
  }
  if (apart && answer.exitStatus === 0) {
    return { problem: { reason: `tools/conform was relayed as exiting with status 0, which says that nothing is wrong in ${area}, together with pass rates more than ${GAP_POINTS} points apart`, ...detail } }
  }
  return { over: apart }
}

// What the probe author reports of a holdout it drew again.
const REDRAW = {
  type: 'object',
  properties: {
    changedProbes: { type: 'array', items: { type: 'string' }, description: 'the id <Module>/<Area>/<name> of every probe that was written, changed, or moved to the other set' },
    committed: { type: 'boolean', description: 'true when every probe of the area in the shard is committed' },
  },
  required: ['changedProbes', 'committed'],
}
// All the probe author learns of the measure is that the holdout is not a sample: no rate, no
// result, and no name of a probe, so that the holdout is drawn and not chosen by what passes.
const redrawPrompt = (area, memo, round) => `The holdout of the baseline API area ${area} (${memo}) is ${round > 1 ? 'still ' : ''}not a sample of the behaviors its public probes observe${round > 1 ? ', after you drew it again' : ''}, and it has to be one (PROMPT.md §7.4, RULEBOOK R27 and R60): about one probe in five, spread over all the behaviors of the area in the proportions the public set has them, each holdout probe beside a public probe that observes the same behavior with other inputs. That is all you are told, and it is all you may use. Draw the holdout again. List the behaviors the public probes observe, from the memo and the public probes alone, group by group (each symbol of the api-docs entries and each item of the memo with its normal, boundary, and interaction cases), and give every group its share of the holdout: where the holdout has more than a fifth of a group, move holdout probes of that group to conformance/probes/${area}/ with their source unchanged but for what the path decides (R18); where it has less, write new holdout probes for that group, with inputs of their own. Never move a probe that is or was public into the holdout, because its golden stays where implementers read it, and delete no probe. Decide which probes the holdout holds by the behaviors alone, without knowing which probes pass: do not run tools/conform, make conform, or a build of the probes, do not read conformance/STATUS.json, a list of passing probes, or the output of an earlier run, and do not choose, shape, or place a probe by whether you expect it to build, pass, fail, or trap on Linux; the oracle's build decides whether its API names and types are right and the simulator decides its values (PROMPT_AMENDMENTS item 24). Never edit, add, or delete a golden: the oracle writes the golden of every probe you list. List under changedProbes the id <Module>/<Area>/<name> of every probe you wrote, changed, or moved, of both sets, and an empty list when there is none.`

async function baselineArea(item) {
  const area = item.id
  const base = { id: area, module: item.module, reviewers: item.reviewers, baseline: true }
  const lost = stage => ({ ...base, status: 'lost', stage })

  // A retry continues from the commits an earlier run left under the same trailer. A commit of the
  // quarantine list alone is not such work: it holds no memo and no probe.
  const held = await authoredCommitsOf(area, 'held', item.critical)
  if (held.problem) return { ...lost('commit-check'), ...held.problem }
  let state = { publicProbes: 0, holdoutProbes: 0, withoutGolden: 0 }
  if (held.commits.length > 0) {
    const found = await stateOf(area, item.critical)
    if (found.problem) return { ...lost('state'), ...found.problem }
    state = found.state
  }
  const list = await quarantineCommitted(area, base, item.critical, 'start')
  if (list) return list
  const specDone = state.publicProbes >= 1 && state.holdoutProbes >= 1
  let memo = `the spec memo of the area under docs/spec/${item.module}/`

  if (!specDone) {
    const earlier = held.commits.length > 0
      ? ` An earlier run of this unit left ${held.commits.length} commits in the shard under the same trailer. Continue from what they hold: write only what is missing, and do not write again or rewrite a memo, an api-docs entry, or a probe that is already committed.`
      : ''
    const spec = await agent(
      `${read('PROMPT.md §7.1 and §7.5–7.6')}${where(area)}
Carry out steps 2–3 of PROMPT.md §7.6 for the baseline API area ${area} (PROMPT_AMENDMENTS item 24): the spec memo in docs/spec/ and the api-docs entries. The module ${item.module} has no target in Package.swift: write no declarations and nothing under Sources/.${NO_PROBES}${earlier}${BASELINE_RULE} Do not read implementation bodies. Commit.`,
      { label: `spec ${area}`, phase: 'Spec and probes', schema: SPEC, ...ROLES.spec })
    if (!spec) return lost('spec')
    if (spec.committed !== true && held.commits.length === 0) {
      return { ...lost('spec'), reason: `the spec author reported that it committed nothing and the unit holds no commit but those of ${QUARANTINE_LIST} alone, so the probe author would have no memo` }
    }
    const probes = await agent(
      `${read('PROMPT.md §7.1 and §7.5–7.6')}${where(area)}
Carry out step 4 of PROMPT.md §7.6 for the baseline API area ${area} (PROMPT_AMENDMENTS item 24), from the spec memo ${spec.specMemo} and the api-docs entries of the area: the compile probes and the probes (about 20% of them in conformance/holdout/, at least one). The module ${item.module} has no target in Package.swift, so \`import ${item.module}\` in a probe is the toolchain's module: write no declarations and nothing under Sources/, and do not shape a probe so that it builds or passes on Linux, because the oracle's build decides whether its API names and types are right and the simulator decides its values.${MEMO_IS_NOT_YOURS}${earlier}${PROBE_RULES}${BASELINE_RULE} Do not read implementation bodies. Commit.`,
      { label: `probes ${area}`, phase: 'Spec and probes', schema: PROBES, ...ROLES.probes })
    if (!probes) return lost('probes')
    if (probes.committed !== true) {
      return { ...lost('probes'), reason: 'the probe author did not report that every probe of the area is committed, so the oracle and the reviewer would not have them' }
    }
    if (probes.publicProbeCount < 1 || probes.holdoutProbeCount < 1) {
      const undone = await revertUnit(area, item.critical)
      return { ...base, status: 'sendback', reason: 'the area has no public probes or no holdout probes', ...undone }
    }
    memo = `spec memo ${spec.specMemo}`
  }

  if (!specDone || state.withoutGolden > 0) {
    const registered = await oracleStage(area, base, item.critical, `every probe of the area ${area} (public and holdout) that has no golden of its present source`, { oracle: 'oracle', fix: 'probe-fix' })
    if (registered.stop) return registered.stop
  }

  // The gap is measured on every run, a retry that asks no oracle included: an earlier run may have
  // ended over the limit or in the middle of a redraw (RULEBOOK R53).
  for (let redraws = 0; ; redraws += 1) {
    const gap = await holdoutGap(area, item.critical, redraws + 1)
    if (gap.problem) return { ...lost('holdout-measure'), ...gap.problem }
    base.holdoutRedraws = redraws
    if (!gap.over) break
    const unrepaired = why => ({ ...base, status: 'holdout-gap', stage: 'holdout-measure', reason: `tools/conform puts the public and holdout pass rates of ${area} more than ${GAP_POINTS} points apart, ${why}; the baseline gate would refuse the unit as it stands, so it was not reviewed and not submitted, and its commits stay in the shard (harness/CYCLE.md step 7)` })
    if (redraws === GAP_REDRAWS) return unrepaired(`and they still are after the probe author drew the holdout again ${GAP_REDRAWS} times in this run`)
    const drawn = await agent(
      `${read('PROMPT.md §2.3, §7.1, §7.4, and §7.5–7.6')}${where(area)}
${redrawPrompt(area, memo, redraws + 1)}${PROBE_RULES}${BASELINE_RULE} Commit.`,
      { label: `redraw${redraws + 1} ${area}`, phase: 'Oracle', schema: REDRAW, ...ROLES.probes })
    if (!drawn) return lost('holdout-redraw')
    if (!Array.isArray(drawn.changedProbes) || !drawn.changedProbes.every(id => typeof id === 'string' && id.startsWith(`${area}/`) && /^[A-Za-z0-9_]+$/.test(id.slice(area.length + 1)))) {
      return { ...lost('holdout-redraw'), reason: `the probe author's list of the probes it changed is not a list of probe ids of ${area}, so they cannot be sent to the oracle again` }
    }
    if (drawn.committed !== true) {
      return { ...lost('holdout-redraw'), reason: 'the probe author did not report that every probe of the area is committed, so the oracle and the reviewer would not have the holdout it drew again' }
    }
    base.holdoutRedraws = redraws + 1
    if (drawn.changedProbes.length === 0) return unrepaired('and the probe author, asked to draw the holdout again, changed no probe')
    const again = [...new Set(drawn.changedProbes)]
    const asked = await oracleStage(area, base, item.critical, `these probes of the area ${area}, which the probe author wrote, changed, or moved to the other set when it drew the holdout again, so that none of them has a golden of its present source in its present set: ${JSON.stringify(again)}`, { oracle: `oracle-redraw${redraws + 1}`, fix: `probe-redraw-fix${redraws + 1}` })
    if (asked.stop) return asked.stop
  }

  // The reviewers read harness/item diff, which is the spec, probe, and golden commits of the unit.
  // Checked on every run: a retry that asks no oracle may hold the goldens an earlier run left uncommitted.
  const uncommitted = await goldensCommitted(area, base, item.critical, 'review')
  if (uncommitted) return uncommitted
  const toReview = await commitsOf(area, 'review', 'Review', item.critical)
  if (toReview.problem) return { ...lost('commit-check'), ...toReview.problem }
  if (toReview.commits.length === 0) {
    return { ...lost('commit-check'), reason: `harness/item diff ${area} is empty: harness/item commits lists no unmerged commit of the shard with the trailer "Item: ${area}", so there is no spec memo and no probe to review` }
  }
  const diff = `cd ${args.shardDir} && harness/item diff ${area}`
  const reviewers = item.reviewers === 2 ? [1, 2] : [1]
  const reviews = (await parallel(reviewers.map(n => () =>
    agent(
      `${read('PROMPT.md §2.3, §4.4, §7.1, and §7.5–7.6')}
Review the unit of the baseline API area ${area} (${memo}). Its module has no target in Package.swift (PROMPT_AMENDMENTS item 24), so the unit is the spec memo, the api-docs entries, the probes, and their goldens, and there is no implementation. Obtain the diff with: ${diff}. Read only the diff and the files it touches. Assume the memo and the probes are wrong, and enumerate: a behavior the memo states without a source or against its source, an api-docs entry that disagrees with the documentation, a probe that breaks a rule of §7.1, checks more than one behavior, or does not check what the memo says, a public symbol or an "unspecified" item without its probes, a holdout that does not cover the behaviors of the public set, and anything written under Sources/. A golden that the oracle did not write, and a probe shaped to pass on Linux instead of observing iOS, are must-fix findings. That a probe fails or traps on Linux is not a finding: the simulator is the standard, and such a probe is recorded as failing. Name in every finding the file it is in, and for a probe that is missing the directory it belongs in (conformance/probes/<Module>/<Area>/). Do not fix anything.`,
      { label: `review${n} ${area}`, phase: 'Review', schema: FINDINGS, ...ROLES.reviewer })))).map(r => (r ? r.findings : null))
  if (reviews.length !== reviewers.length || reviews.some(r => r === null)) return lost('review')
  const findings = reviews.flat()

  // Probes and goldens are never the fixer's: their findings go to the probe author, and every
  // probe it changes goes to the oracle again, which alone writes a golden.
  const probeFindings = findings.filter(inProbes)
  const otherFindings = findings.filter(f => !inProbes(f))
  let fixed = 0
  let declined = []
  let outOfScope = []
  // A must-fix finding in a golden has one remedy, which no agent may decline: the oracle writes
  // that golden again (PROMPT.md 2.3 item 3). A golden the oracle cannot be asked for is not merged.
  const suspect = probeFindings.filter(f => f.mustFix === true && inGoldens(f))
  const rewrite = suspect.map(f => goldenProbe(f, area).id)
  if (rewrite.some(id => id === undefined)) {
    const files = suspect.filter(f => goldenProbe(f, area).id === undefined).map(f => f.file)
    const undone = await revertUnit(area, item.critical)
    return { ...base, status: 'sendback', findings, reason: `the review has a must-fix finding in a golden that is not the golden of one probe of ${area} (${JSON.stringify(files)}), so the oracle cannot be asked to write it again and nobody else may change it`, ...undone }
  }
  if (probeFindings.length > 0) {
    const repaired = await agent(
      `${read('PROMPT.md §2.3, §7.1, §7.2, and §7.5–7.6')}${where(area)}
The review of the baseline API area ${area} (${memo}) found these in its probes and goldens: ${JSON.stringify(probeFindings)}. For every must-fix finding correct the probe or write the one that is missing, and correct the spec memo or the api-docs entry when the same mistake is there, or say under declined why it is not a defect. Correct a probe only so that it observes iOS as the documentation describes, never so that it passes on Linux: a probe that fails there stays failing (PROMPT_AMENDMENTS item 24). Never edit, add, or delete a golden, and delete no probe: the oracle writes the golden of a changed probe again, and it writes again every golden with a must-fix finding of its own whatever you answer, so such a finding is neither counted under fixed nor listed under declined. List under changedProbes the id <Module>/<Area>/<name> of every probe whose source you changed or added, public and holdout, and an empty list when there is none.${PROBE_RULES}${BASELINE_RULE} Commit.`,
      { label: `probe-review ${area}`, phase: 'Fix', schema: PROBE_FIX, ...ROLES.probes })
    if (!repaired) return lost('probe-review')
    if (!Array.isArray(repaired.changedProbes) || !repaired.changedProbes.every(id => typeof id === 'string' && id.startsWith(`${area}/`))) {
      return { ...lost('probe-review'), reason: `the probe author's list of the probes it changed is not a list of probe ids of ${area}, so they cannot be sent to the oracle again` }
    }
    // Every must-fix finding in a probe is fixed or declined with a reason; one that the answer
    // leaves out would reach the merge unanswered.
    const owed = probeFindings.filter(f => f.mustFix === true).length - suspect.length
    if (!count(repaired.fixed) || !Array.isArray(repaired.declined) || repaired.fixed + repaired.declined.length < owed) {
      return { ...lost('probe-review'), reason: `the probe author's answer accounts for fewer than the ${owed} must-fix findings in the probes of ${area} (fixed ${JSON.stringify(repaired.fixed)}, declined ${Array.isArray(repaired.declined) ? repaired.declined.length : JSON.stringify(repaired.declined)}), so the rest would be merged unanswered` }
    }
    fixed += repaired.fixed
    declined = declined.concat(repaired.declined)
    const again = [...new Set(repaired.changedProbes.concat(rewrite))]
    if (again.length > 0) {
      const asked = await oracleStage(area, base, item.critical, `these probes of the area ${area}, each of which was changed after the review, so that its golden is of an earlier source, or has a golden that the review found not to be the oracle's, so that the oracle writes every one of these goldens again: ${JSON.stringify(again)}`, { oracle: 'oracle-again', fix: 'probe-refix' })
      if (asked.stop) return asked.stop
      const left = await goldensCommitted(area, base, item.critical, 'merge')
      if (left) return left
    }
  }
  if (otherFindings.length > 0) {
    const scope = `the baseline API area ${area}: its spec memo, its api-docs entries, and the other files the commits of this unit already touch, but never a probe or a golden`
    const verdict = await agent(
      `${read('PROMPT.md §2.3 and §7.4')}${where(area)}
Apply the review findings for the baseline API area ${area} (${memo}): ${JSON.stringify(otherFindings)}. Fix every must-fix finding, or say why it is not a defect. This unit covers ${scope}. When a must-fix finding names a file outside that, do not edit the file and do not skip the finding silently: list it under outOfScope with its file, its problem, and the change that file needs. Such a finding does not count in fixed, and declined is only for findings that are not defects; report an empty outOfScope when there is none. Report 0 for secondReviewerNewDefects. Do not edit, add, or delete a probe or a golden, and write nothing under Sources/: the module has no target in Package.swift (PROMPT_AMENDMENTS item 24). Then run make check and commit.`,
      { label: `fix ${area}`, phase: 'Fix', schema: VERDICT, ...fixerFor(item.critical) })
    if (!verdict) return lost('fix')
    fixed += verdict.fixed
    declined = declined.concat(verdict.declined)
    outOfScope = verdict.outOfScope
  }

  const linux = await failingProbes(area, item.critical)
  if (linux.problem) return { ...lost('baseline-results'), ...linux.problem }

  return finish(area, { ...base, findings, fixed, declined, secondReviewerNewDefects: 0, outOfScope, failingPublicProbes: linux.failing }, item.critical, item.reviewers, area, true)
}

// ---- The way back from the review to the probe author in an implementing area (ADR-0049) ----
// The fixer may not edit probes (PROMPT_AMENDMENTS item 15), so a finding that only a probe can
// answer was left standing, the fixer's own judge failed, and the unit was submitted all the same
// and sent back (Foundation/NSError, three times). The must-fix findings in probes, goldens, and the
// memo, and the fixer's requests for probes, go to the probe author, the changed probes go to the
// oracle, the implementer runs once more on the new goldens, the reviewer reads the unit again
// (PROMPT.md 4.4: what was committed after a review has had no reviewer), and the fixer judges again.
// How often one run hands the unit back to the probe author.
const PROBE_RETURNS = 2
const inMemo = finding => typeof finding.file === 'string' && /(^|\/)docs\/spec\//.test(finding.file)
// Whether a finding, or a point of the fixer, is in what the probe author of the area answers for: a
// probe or a probe directory of the area, of either set, or the golden of one probe of the area. A
// point in a probe or a golden of another area is not this author's and not this oracle request's.
function ofArea(point, area) {
  if (point === null || typeof point !== 'object' || !inProbes(point)) return false
  if (inGoldens(point)) return goldenProbe(point, area).id !== undefined
  return `${point.file.replace(/^(.*\/)?conformance\/(probes|holdout)\//, '')}/`.startsWith(`${area}/`)
}
// What one return gives the probe author: {source, asked, rewrite, owed}, or null when there is
// nothing for it. asked is what it is given, rewrite the probes whose goldens the oracle writes
// again whatever the author answers (a must-fix finding in a golden has that one remedy, which no
// agent may decline: PROMPT.md 2.3 item 3), and owed how many of asked it has to account for.
// Of a review: the findings in the probes and goldens of the area when one of them is must-fix, and
// the must-fix findings in the memo beside them, each of which is owed an answer like a probe's.
function reviewPoints(found, area) {
  const mine = found.filter(f => ofArea(f, area))
  const must = mine.filter(f => f.mustFix === true)
  if (must.length === 0) return null
  const memos = found.filter(f => f.mustFix === true && inMemo(f))
  const suspect = must.filter(inGoldens)
  return { source: 'review', asked: mine.concat(memos), rewrite: [...new Set(suspect.map(f => goldenProbe(f, area).id))], owed: must.length - suspect.length + memos.length }
}
// Of the fixer: its points outside the unit that are in the probes or goldens of the area.
function requestPoints(points, area) {
  const mine = points.filter(p => ofArea(p, area))
  if (mine.length === 0) return null
  const suspect = mine.filter(inGoldens)
  return { source: 'fixer', asked: mine, rewrite: [...new Set(suspect.map(p => goldenProbe(p, area).id))], owed: mine.length - suspect.length }
}
// What the fixer of an implementing area reports: the verdict, and the exit status of its judge.
const AREA_VERDICT = {
  type: 'object',
  properties: {
    ...VERDICT.properties,
    judgeExitStatus: { type: 'integer', description: 'the number after "exit=" on the last line the last run of the judge of this prompt printed; -1 when there is no such line' },
  },
  required: [...VERDICT.required, 'judgeExitStatus'],
}
// The command `make conform HOLDOUT=1 FILTER=<area>` runs (PROMPT.md 7.4), without make around it:
// make exits with 2 for every recipe that failed, which would hide whether the comparator judged
// (status 0 or 1, judgedExit) or the run itself failed (2 or 3).
const fixerJudge = area => `tools/conform --filter ${area} --holdout; echo "exit=$?"`

// One return to the probe author: {changed}, whether a probe was changed and sent to the oracle, with
// what the author declined, or {stop} with the result that ends the unit. points is what
// reviewPoints or requestPoints made of the findings of a review or the requests of the fixer.
async function probeReturn(area, memo, base, critical, n, points) {
  const { asked, rewrite, owed } = points
  const lost = reason => ({ stop: { ...base, status: 'lost', stage: 'probe-return', ...reason } })
  const from = points.source === 'review'
    ? `The review of the API area ${area} (${memo}) found these in its probes, its goldens, and its spec memo: ${JSON.stringify(asked)}. Every one of them with mustFix true is owed an answer, a finding in the memo like one in a probe.`
    : `The fixer of the API area ${area} (${memo}), who may not edit probes, could not answer these without a change to the probes: ${JSON.stringify(asked)}. Every one of them is owed an answer.`
  const repaired = await agent(
    `${read('PROMPT.md §2.3, §7.1, §7.2, §7.4, and §7.5–7.6')}${where(area)}
${from} For each of those correct the probe or write the one that is missing, and correct the line of the spec memo or the api-docs entry that holds the same mistake, and count it under fixed, or say under declined why it is not a defect or needs no probe. A behavior that only a holdout probe observes gets public probes that observe the same behavior with other inputs and that record it whole, so that an implementation can hold the rule and not a sample of it (RULEBOOK R60), and an "Unspecified" item without a public probe gets one (R59). Correct a probe only so that it observes iOS as the documentation describes, never so that the implementation passes it: a probe the implementation fails stays failing (PROMPT.md §2.3 item 3). Do not read implementation bodies. Never edit, add, or delete a golden, and delete no probe: the oracle writes the golden of a changed probe again, and it writes again every golden with a must-fix finding of its own whatever you answer, so such a finding is neither counted under fixed nor listed under declined. List under changedProbes the id <Module>/<Area>/<name> of every probe whose source you changed or added, of both sets, and an empty list when there is none.${MEMO_IS_NOT_YOURS}${PROBE_RULES} Commit.`,
    { label: `probe-return${n} ${area}`, phase: 'Fix', schema: PROBE_FIX, ...ROLES.probes })
  if (!repaired) return lost({})
  if (!Array.isArray(repaired.changedProbes) || !repaired.changedProbes.every(id => typeof id === 'string' && id.startsWith(`${area}/`) && /^[A-Za-z0-9_]+$/.test(id.slice(area.length + 1)))) {
    return lost({ reason: `the probe author's list of the probes it changed is not a list of probe ids of ${area}, so they cannot be sent to the oracle again` })
  }
  if (!count(repaired.fixed) || !Array.isArray(repaired.declined) || repaired.fixed + repaired.declined.length < owed) {
    return lost({ reason: `the probe author's answer accounts for fewer than the ${owed} points it was given for the probes of ${area} (fixed ${JSON.stringify(repaired.fixed)}, declined ${Array.isArray(repaired.declined) ? repaired.declined.length : JSON.stringify(repaired.declined)}), so the rest would be merged unanswered` })
  }
  if (repaired.changedProbes.length > 0 && repaired.committed !== true) {
    return lost({ reason: 'the probe author did not report that the probes it changed are committed, so the oracle, the implementer, and the gate would not have them' })
  }
  const again = [...new Set(repaired.changedProbes.concat(rewrite))]
  if (again.length === 0) return { changed: false, declined: repaired.declined }
  const asked2 = await oracleStage(area, base, critical, `these probes of the area ${area}, each of which was changed after the review, so that its golden is of an earlier source, or has a golden that the review found not to be the oracle's, so that the oracle writes every one of these goldens again: ${JSON.stringify(again)}`, { oracle: `oracle-return${n}`, fix: `probe-return-fix${n}` })
  if (asked2.stop) return { stop: asked2.stop }
  const left = await goldensCommitted(area, base, critical, `return${n}`)
  if (left) return { stop: left }
  return { changed: true, declined: repaired.declined }
}

// The implementer once more, on the goldens of the probes that changed: null, or the result of a lost
// unit. It is told that probes changed and nothing else: no finding, no request, and no id of a
// probe, because each may name or quote a probe of the set it does not read (PROMPT.md 7.4, R56).
// It may have nothing to commit, and the changed probes are then what the next review reads; a
// commit it reports counts only when harness/item lists one that was not there before it ran.
async function implementAgain(area, memo, base, critical, n) {
  const lost = (stage, more) => ({ ...base, status: 'lost', stage, ...more })
  const before = await commitsOf(area, `before-again${n}`, 'Implement', critical)
  if (before.problem) return lost('commit-check', before.problem)
  const done = await agent(
    `${read('PROMPT.md §2.3 and §7.6')}${where(area)}
Carry out step 6 of PROMPT.md §7.6 for the API area ${area} once more: probes of the area were added or changed after the review of this unit, and the oracle has written their goldens. The unit already holds an implementation, committed under the same trailer: continue from it and do not write it again. Implement until every public probe passes (make conform FILTER=${area}), as the general behavior the spec memo and the goldens show and never as a table of the inputs the probes happen to use (RULEBOOK R10). The spec memo is ${memo}. Do not read conformance/holdout/ or conformance/goldens/_holdout/, and do not change probes or goldens. Commit; when every public probe already passes, commit nothing and say so.`,
    { label: `impl-again${n} ${area}`, phase: 'Implement', schema: WORK, ...implementerFor(critical) })
  if (!done) return lost('implement')
  if (done.committed !== true) return null
  const after = await commitsOf(area, `after-again${n}`, 'Review', critical)
  if (after.problem) return lost('commit-check', after.problem)
  if (!after.commits.some(name => !before.commits.includes(name))) {
    return lost('commit-check', { reason: `the implementer that ran again reported a commit, but harness/item commits ${area} lists none that was not there before it ran, so the next review would not read what it wrote` })
  }
  return null
}

const results = await pipeline(args.items, async item => {
  if (item.baseline !== undefined && typeof item.baseline !== 'boolean') {
    return { id: item.id, module: item.module, reviewers: item.reviewers, status: 'lost', stage: 'arguments', reason: `baseline must be true or false as tools/next-work prints it, and it is ${JSON.stringify(item.baseline)}` }
  }
  if (item.baseline === true) return baselineArea(item)
  const area = item.id
  const base = { id: area, module: item.module, reviewers: item.reviewers }
  const lost = stage => ({ ...base, status: 'lost', stage })

  const list = await quarantineCommitted(area, base, item.critical, 'start')
  if (list) return list
  const spec = await agent(
    `${read('PROMPT.md §7.1 and §7.5–7.6')}${where(area)}
Carry out steps 2–3 of PROMPT.md §7.6 for the API area ${area}: the spec memo in docs/spec/, the api-docs entries, and the public declarations with nashiUnimplemented("<Type.member>") bodies.${NO_PROBES} Do not read implementation bodies. Check that the declarations build with harness/build-request. Commit.`,
    { label: `spec ${area}`, phase: 'Spec and probes', schema: SPEC, ...ROLES.spec })
  if (!spec) return lost('spec')
  if (spec.committed !== true) {
    // On a retry the spec of an earlier run is already committed; only a unit without any commit has
    // nothing for the oracle and the implementer. A commit of the quarantine list alone is no memo.
    const held = await authoredCommitsOf(area, 'spec', item.critical)
    if (held.problem) return { ...lost('spec'), ...held.problem }
    if (held.commits.length === 0) {
      return { ...lost('spec'), reason: `the spec author reported that it committed nothing and the unit holds no commit but those of ${QUARANTINE_LIST} alone, so the probe author would have no memo` }
    }
  }
  const probes = await agent(
    `${read('PROMPT.md §7.1 and §7.5–7.6')}${where(area)}
Carry out step 4 of PROMPT.md §7.6 for the API area ${area}, from the spec memo ${spec.specMemo}, the api-docs entries, and the public declarations of the area: the compile probes and the probes (about 20% of them in conformance/holdout/, at least one). When an earlier run of this unit left probes in the shard, write only what is missing.${MEMO_IS_NOT_YOURS}${PROBE_RULES} Do not read implementation bodies. Commit.`,
    { label: `probes ${area}`, phase: 'Spec and probes', schema: PROBES, ...ROLES.probes })
  if (!probes) return lost('probes')
  if (probes.committed !== true) {
    return { ...lost('probes'), reason: 'the probe author did not report that every probe of the area is committed, so the oracle and the implementer would not have them' }
  }
  if (probes.publicProbeCount < 1 || probes.holdoutProbeCount < 1) {
    const undone = await revertUnit(area, item.critical)
    return { ...base, status: 'sendback', reason: 'the area has no public probes or no holdout probes', ...undone }
  }

  const registered = await oracleStage(area, base, item.critical, `every new probe of the area ${area} (public and holdout)`, { oracle: 'oracle', fix: 'probe-fix' })
  if (registered.stop) return registered.stop
  const uncommitted = await goldensCommitted(area, base, item.critical, 'implement')
  if (uncommitted) return uncommitted

  // Listed after the spec and oracle stages, whose commits carry the same trailer as the implementer's.
  const before = await commitsOf(area, 'before', 'Implement', item.critical)
  if (before.problem) return { ...lost('commit-check'), ...before.problem }
  const done = await agent(
    `${read('PROMPT.md §2.3 and §7.6')}${where(area)}
Carry out step 6 of PROMPT.md §7.6 for the API area ${area}: implement until every public probe passes (make conform FILTER=${area}). The spec memo is ${spec.specMemo}. Do not read conformance/holdout/ or conformance/goldens/_holdout/, and do not change probes or goldens. Commit.`,
    { label: `impl ${area}`, phase: 'Implement', schema: WORK, ...implementerFor(item.critical) })
  if (!done) return lost('implement')
  // An implementer has nothing to commit when the code already does what the goldens show (cycle 43,
  // Combine/Sink). The memo, probes, and goldens the unit holds are then its diff: they are reviewed
  // and the gate judges them, whatever the implementer reported (PROMPT_AMENDMENTS item 14).
  const nothing = await nothingToReview(area, done, before.commits, true, item.critical)
  if (nothing) return { ...base, status: 'lost', ...nothing }

  const memo = `spec memo ${spec.specMemo}`
  const what = `the API area ${area} (${memo})`
  const reviewed = await reviewUnit(area, what, item.reviewers)
  if (!reviewed) return lost('review')
  // The findings of every review of the run, in order, and the reviews of the last one.
  let findings = reviewed.findings
  let reviews = reviewed.reviews
  base.probeReturns = 0
  let probeDeclined = []
  // The findings the probe author was given: they are not the fixer's to answer.
  const handed = []

  // A golden that the oracle cannot be asked for is not merged, whichever review found it.
  const strayGolden = async found => {
    const files = found.filter(f => f.mustFix === true && inGoldens(f) && goldenProbe(f, area).id === undefined).map(f => f.file)
    if (files.length === 0) return null
    const undone = await revertUnit(area, item.critical)
    return { ...base, status: 'sendback', findings, reason: `the review has a must-fix finding in a golden that is not the golden of one probe of ${area} (${JSON.stringify(files)}), so the oracle cannot be asked to write it again and nobody else may change it`, ...undone }
  }

  const scope = `the API area ${area}: its implementation and tests in the module ${item.module}, its spec memo, its api-docs entries, and the other files the commits of this unit already touch, but never a probe or a golden`
  const judge = fixerJudge(area)
  const judgeName = judge.split(';')[0]
  let fixes = 0
  const fix = () => {
    // A finding in the probes or goldens of the area is the fixer's to report only when it is
    // must-fix and the probe author could not be given it, the returns of the run being used up.
    const forFixer = findings.filter(f => !ofArea(f, area) || (f.mustFix === true && !handed.includes(f)))
    const unanswered = forFixer.some(f => ofArea(f, area))
    const again = fixes > 0
    return agent(
      `${read('PROMPT.md §2.3 and §7.4')}${where(area)}
${again ? `An earlier fixer of this run applied the review findings for ${what}. Since then the probe author changed probes of the area, the oracle wrote their goldens, the implementer ran once more, and the unit was reviewed again: the findings of every review of this run are in the list. Go through the findings again in the tree as it is now` : `Apply the review findings for ${what}`}: ${JSON.stringify(forFixer)}. Fix every must-fix finding, or say why it is not a defect. ${handed.length > 0 ? 'The must-fix findings in probes and goldens that the probe author was given are not in this list: the probe author answered them, and was given the must-fix findings in the spec memo too, for the probes they ask for, so fix in the memo what is still wrong there. ' : ''}${unanswered ? `A finding of this list whose file is a probe or a golden of the area is one the probe author could not be given, because one run hands the unit back to it at most ${PROBE_RETURNS} times: you may not edit that file, so list the finding under outOfScope. ` : ''}This unit covers ${scope}. When a must-fix finding names a file outside that, do not edit the file and do not skip the finding silently: list it under outOfScope with its file, its problem, and the change that file needs. Such a finding does not count in fixed, and declined is only for findings that are not defects; report an empty outOfScope when there is none. When a finding stands or the judge below fails because a probe is missing or wrong (a behavior that only a holdout probe observes, RULEBOOK R60, or an "Unspecified" item without its public probe, R59), that is such a point too: you may not edit a probe, and you never make the implementation answer a holdout probe that no public probe stands for, so list it under outOfScope with the file of the probe, or conformance/probes/${area}/ for a probe that is missing, as its file, and say in needed what the probes have to observe. Every point whose file is a probe, a probe directory, or the golden of a probe of this area goes to the probe author or, for a golden, to the oracle. ${reviews.length === 2 ? `Reviewer 1 had reported: ${JSON.stringify(reviews[0].filter(f => f.mustFix).map(f => f.problem))}. For secondReviewerNewDefects, count the real defects among the findings above that reviewer 1 had not reported.` : 'Report 0 for secondReviewerNewDefects.'} If a fuzzer for the module ${item.module} exists under fuzz/, also run 10,000 fuzz cases. Commit. Then, after your last commit, run the judge of the area with its holdout, which is the command that make conform HOLDOUT=1 FILTER=${area} runs (PROMPT.md §7.4), by the three steps that follow and never through make, whose exit status does not say whether the comparator judged.
${longRun(`judge-${area}`, judge)}cd ${args.shardDir} and run: ${judge}. Set judgeExitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line: report what it printed and not what you expect (RULEBOOK R33). Status 0 says that the area passes with its holdout, 1 that the comparator judged it and not everything passes, and any other status or no exit line that it did not judge; a unit whose judge does not exit with status 0 is not submitted. When it exits with status 1, read what it printed: fix what is the implementation's and commit, list under outOfScope what only a probe can answer, and when you committed anything run the judge again by the same three steps. The status you report is that of its last run, which must be of the tree as you leave it.`,
      { label: `${again ? `fix-again${base.probeReturns}` : 'fix'} ${area}`, phase: 'Fix', schema: AREA_VERDICT, ...fixerFor(item.critical) })
  }

  const stray = await strayGolden(findings)
  if (stray) return stray
  let pending = reviewPoints(findings, area)
  let verdict = null
  for (;;) {
    if (pending && base.probeReturns < PROBE_RETURNS) {
      base.probeReturns += 1
      const back = await probeReturn(area, memo, base, item.critical, base.probeReturns, pending)
      if (back.stop) return back.stop
      probeDeclined = probeDeclined.concat(back.declined)
      if (pending.source === 'review') handed.push(...pending.asked)
      pending = null
      if (back.changed) {
        // Probes changed and the implementer may have committed: none of it has had a reviewer, so
        // the unit is reviewed again before a fixer judges it, and that review's findings go the
        // same ways as the first one's.
        const again = await implementAgain(area, memo, base, item.critical, base.probeReturns)
        if (again) return again
        const next = await reviewUnit(area, what, item.reviewers, base.probeReturns)
        if (!next) return lost('review')
        findings = findings.concat(next.findings)
        reviews = next.reviews
        const strayAgain = await strayGolden(next.findings)
        if (strayAgain) return strayAgain
        pending = reviewPoints(next.findings, area)
        verdict = null
        continue
      }
    }
    // The verdict of a fixer stands while nothing was committed after it.
    if (verdict) break
    verdict = await fix()
    fixes += 1
    if (!verdict) return lost('fix')
    if (!Array.isArray(verdict.outOfScope)) return { ...lost('fix'), reason: 'the fixer reported its points outside the unit as something other than a list, so its requests for probes are not known' }
    pending = requestPoints(verdict.outOfScope, area)
    if (!pending || base.probeReturns === PROBE_RETURNS) break
  }

  const answered = { ...base, findings, secondReviewerNewDefects: verdict.secondReviewerNewDefects, outOfScope: verdict.outOfScope, probeDeclined }
  // Only a comparator that judged says anything of the area: status 0 or 1. A judge that was cut off,
  // failed to run, or was not relayed is a failure of the machinery, which is lost and runs again
  // (RULEBOOK R54), and never the status of a unit whose judge failed.
  const relayed = verdict.judgeExitStatus
  if (!judgedExit(relayed)) {
    return { ...answered, status: 'lost', stage: 'fix', reason: `the judge of the fixer (${judgeName}, run in the shard) was relayed with ${relayed === undefined ? 'no exit status' : `exit status ${JSON.stringify(relayed)}`}; the comparator exits with 0 or 1 when it judged and with another status, or without an exit line, when the run failed or was cut off, so it is not known whether the area passes with its holdout, and the unit was neither submitted nor reverted` }
  }
  // The gate judges the same probes with the same comparator, so a unit whose fixer saw the judge
  // fail would come back as a sendback and be reverted. It is not submitted: its commits stay in the
  // shard for the next run, and only the gate's own verdict ever counts as a failure or as a merge.
  if (relayed !== 0) {
    return { ...answered, status: 'judge-failing', stage: 'fix', judgeExitStatus: relayed, reason: `the fixer relayed exit status ${relayed} of ${judgeName}, run in the shard after its last commit: the comparator judged the area with its holdout and not everything passes; the probe author was given findings or requests for probes ${base.probeReturns} times in this run, of the ${PROBE_RETURNS} one run allows, so harness/merge-request could only send the unit back and was not run, and the commits of the unit stay in the shard; the item is launched again in a later cycle and continues from them, and after two such results in a row for one item it is not launched a third time but decided by PROMPT.md §3` }
  }
  return finish(area, answered, item.critical, item.reviewers, area)
})

return results.map((r, i) => r || { id: args.items[i].id, status: 'lost', stage: 'unknown' })
