export const meta = {
  name: 'burndown',
  description: 'Failing probes grouped by root cause: identify the cause, fix, adversarial review, judge',
  whenToUse: 'When make check is broken or probes fail. args: {milestone, shardDir, groups: [{id, module, area, probes, hint, critical, reviewers}]}; area is the conformance filter that must pass, omitted when only make check is at stake. A result that reached the fixer carries outOfScope: the must-fix findings whose file lies outside the unit, reported and left unfixed (queue each as its own item). Result statuses: merged; sendback (judged and failed, counts as a failure, and reverted: when the result has reverted false, harness/item revert is not known to have succeeded, the commits of the unit may still be in the shard, and the item must not run again until what revertProblem says has been done there); lost (an agent gave no usable answer, or the implementer left no commit for the reviewers to read: not judged, the item stays queued); refused (harness/merge-request refused the unit without judging it: its commits stay in the shard, it is not a failure and never recorded as merged, and running the workflow again does not clear it: follow harness/CYCLE.md step 7).',
  phases: [{ title: 'Implement' }, { title: 'Review' }, { title: 'Fix' }, { title: 'Judge' }],
}

const FABLE = 'claude-fable-5-2'
const OPUS = 'claude-opus-5-5'
const ROLES = {
  spec: { model: FABLE, agentType: 'nashi-spec-author' },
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

// Adversarial review of the unit's own commits (headcount per PROMPT.md 4.4.2), adjudication when
// two reviewers disagree, then the fix. Returns {findings, verdict}, or null when an agent was lost.
// scope says which files the unit covers; the fixer reports a must-fix finding outside it.
async function reviewAndFix(unit, what, scope, critical, reviewerCount, judgeCommand) {
  const diff = `cd ${args.shardDir} && harness/item diff ${unit}`
  const reviewers = reviewerCount === 2 ? [1, 2] : [1]
  const reviews = (await parallel(reviewers.map(n => () =>
    agent(
      `${read('PROMPT.md §2.3 and §4.4')}
Review the change for ${what}. Obtain the diff with: ${diff}. Read only the diff and the files it touches. Assume this change is wrong, and enumerate bugs and §2.3 violations; a changed probe or golden, or a weakened check, is a must-fix finding. Do not fix anything.`,
      { label: `review${n} ${unit}`, phase: 'Review', schema: FINDINGS, ...ROLES.reviewer })))).map(r => (r ? r.findings : null))
  if (reviews.length !== reviewers.length || reviews.some(r => r === null)) return null
  let findings = reviews.flat()
  if (reviews.length === 2 && reviews[0].some(f => f.mustFix) !== reviews[1].some(f => f.mustFix)) {
    const ruling = await agent(
      `${read('PROMPT.md §2.3 and §4.4')}
Two reviewers disagree about the change for ${what} (diff: ${diff}). Reviewer 1: ${JSON.stringify(reviews[0])}. Reviewer 2: ${JSON.stringify(reviews[1])}. Decide for each must-fix finding whether it is a real defect, and return all findings with mustFix set to your ruling.`,
      { label: `adjudicate ${unit}`, phase: 'Review', schema: FINDINGS, ...ROLES.adjudicator })
    if (!ruling) return null
    findings = ruling.findings
  }
  const verdict = await agent(
    `${read('PROMPT.md §2.3 and §7.4')}${where(unit)}
Apply the review findings for ${what}: ${JSON.stringify(findings)}. Fix every must-fix finding, or say why it is not a defect. This unit covers ${scope}. When a must-fix finding names a file outside that, do not edit the file and do not skip the finding silently: list it under outOfScope with its file, its problem, and the change that file needs. Such a finding does not count in fixed, and declined is only for findings that are not defects; report an empty outOfScope when there is none. ${reviews.length === 2 ? `Reviewer 1 had reported: ${JSON.stringify(reviews[0].filter(f => f.mustFix).map(f => f.problem))}. For secondReviewerNewDefects, count the real defects among the findings above that reviewer 1 had not reported.` : 'Report 0 for secondReviewerNewDefects.'} Then run ${judgeCommand} and commit.`,
    { label: `fix ${unit}`, phase: 'Fix', schema: VERDICT, ...fixerFor(critical) })
  return verdict ? { findings, verdict } : null
}

// The merge queue is the judge: it replays only this unit's commits onto main, runs make check
// (and the conformance gate for an area), and fast-forwards main only if everything passes.
async function mergeUnit(unit, critical, reviewerCount, area) {
  const prompt = `${read('PROMPT.md §4.5')}
${mergePrompt(unit, mergeCommand(unit, reviewerCount, area))}`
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
// harness/CYCLE.md step 7, because running this workflow again cannot) | waiting-for-oracle.
// A unit is reverted only when a judge failed it, and its result says whether the revert succeeded.
async function finish(unit, base, critical, reviewerCount, area) {
  const merge = await mergeUnit(unit, critical, reviewerCount, area)
  const outcome = outcomeOf(merge)
  if (outcome === 'merged') return { ...base, status: 'merged' }
  if (outcome === 'sendback') {
    const undone = await revertUnit(unit, critical)
    return { ...base, status: 'sendback', reason: merge.reason, detail: merge.detail, ...undone }
  }
  if (outcome === 'refused') return { ...base, status: 'refused', stage: 'merge', ...unmerged(merge) }
  return { ...base, status: 'lost', stage: 'merge', ...unmerged(merge) }
}

const results = await pipeline(args.groups, async group => {
  const base = { id: group.id, module: group.module, reviewers: group.reviewers }
  const judgeCommand = group.area ? `make check, then make conform HOLDOUT=1 FILTER=${group.area}` : 'make check'
  const before = await commitsOf(group.id, 'before', 'Implement', group.critical)
  if (before.problem) return { ...base, status: 'lost', stage: 'commit-check', ...before.problem }
  const done = await agent(
    `${read('PROMPT.md §2.3 and §7.6')}${where(group.id)}
The following fail and are believed to share one root cause (group ${group.id}): ${JSON.stringify(group.probes || [])}. Hint: ${group.hint || 'none'}. Identify the root cause first and state it. Then fix the implementation, never the probes or goldens, and never by special-casing the failing inputs. Do not read conformance/holdout/; for holdout failures you are told only the area name. Commit.`,
    { label: `fix ${group.id}`, phase: 'Implement', schema: WORK, ...implementerFor(group.critical) })
  if (!done) return { ...base, status: 'lost', stage: 'implement' }
  const nothing = await nothingToReview(group.id, done, before.commits, true, group.critical)
  if (nothing) return { ...base, status: 'lost', rootCause: done.rootCause, ...nothing }
  const scope = `the module ${group.module} and the files the commits of this unit already touch`
  const reviewed = await reviewAndFix(group.id, `the failure group ${group.id}`, scope, group.critical, group.reviewers, judgeCommand)
  if (!reviewed) return { ...base, status: 'lost', stage: 'review' }
  return finish(group.id, { ...base, rootCause: done.rootCause, findings: reviewed.findings, secondReviewerNewDefects: reviewed.verdict.secondReviewerNewDefects, outOfScope: reviewed.verdict.outOfScope }, group.critical, group.reviewers, group.area || null)
})

return results.map((r, i) => r || { id: args.groups[i].id, status: 'lost', stage: 'unknown' })
