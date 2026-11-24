export const meta = {
  name: 'area-loop',
  description: 'Spec, probes, oracle, implement, adversarial review, fix, judge per API area (PROMPT.md 7.6)',
  whenToUse: 'For BACKLOG items of kind area. args: {milestone, shardDir, items: [{id, module, critical, reviewers, sampled, baseline}]} from tools/next-work. A result that reached the fixer carries outOfScope: the must-fix findings whose file lies outside the unit, reported and left unfixed (queue each as its own item). An item with baseline true is a baseline area (its module has no target in Package.swift, PROMPT_AMENDMENTS item 24): no implementer runs, the reviewer reads the spec memo and the probes, findings in probes go to the spec author and the changed probes to the oracle again, the oracle also writes again every golden with a must-fix finding (a must-fix finding in a golden that is not the golden of one probe of the area is a sendback), the unit is merged through the baseline gate, and a result that reached the merge carries failingPublicProbes, the ids of the public probes that are FAIL or TRAP on Linux (list them in docs/known-gaps.md and queue them under the milestone that gives the module its target). Result statuses: merged; sendback (judged and failed, counts as a failure, and reverted: when the result has reverted false, harness/item revert is not known to have succeeded, the commits of the unit may still be in the shard, and the item must not run again until what revertProblem says has been done there); lost (an agent gave no usable answer, or the implementer left no commit for the reviewers to read: not judged, the item stays queued); waiting-for-oracle (the oracle cannot be reached: the item stays queued); refused (harness/merge-request refused the unit without judging it: its commits stay in the shard, it is not a failure and never recorded as merged, and running the workflow again does not clear it: follow harness/CYCLE.md step 7).',
  phases: [{ title: 'Spec and probes' }, { title: 'Oracle' }, { title: 'Implement' }, { title: 'Review' }, { title: 'Fix' }, { title: 'Judge' }],
}

const FABLE = 'claude-fable-5-2'
const OPUS = 'claude-opus-5-5'
const ROLES = {
  spec: { model: FABLE, agentType: 'nashi-spec-author' },
  implementer: { model: OPUS, agentType: 'nashi-implementer' },
  implementerCritical: { model: FABLE, agentType: 'nashi-implementer-critical' },
  reviewer: { model: FABLE, agentType: 'nashi-reviewer' },
  adjudicator: { model: FABLE, agentType: 'nashi-adjudicator' },
  fixer: { model: OPUS, agentType: 'nashi-fixer' },
  fixerCritical: { model: FABLE, agentType: 'nashi-fixer-critical' },
  helper: { model: OPUS, agentType: 'nashi-helper' },
  helperCritical: { model: FABLE, agentType: 'nashi-helper-critical' },
  ruleAmend: { model: FABLE, agentType: 'nashi-rule-amend' },
}
// Every role on a critical path runs on Fable (PROMPT.md 4.4.1).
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
const mergePrompt = command => `cd ${args.shardDir} and run: ${command}. Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line. If it printed a JSON object before that line, set printedJson to true and report merged, status, judged, reason, and detail exactly as that JSON printed them, changing and judging nothing. If it printed no JSON object, set printedJson to false, merged and judged to false, status to lost, and reason to what it printed instead. Do not edit anything and do not retry.`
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
async function mergeUnit(unit, critical, reviewerCount, area, baseline) {
  const merge = await agent(
    `${read('PROMPT.md §4.5')}
${mergePrompt(baseline ? baselineMergeCommand(unit, reviewerCount, area) : mergeCommand(unit, reviewerCount, area))}`,
    { label: `merge ${unit}`, phase: 'Judge', schema: MERGE, ...helperFor(critical) })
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

const SPEC = {
  type: 'object',
  properties: {
    specMemo: { type: 'string' },
    publicProbeCount: { type: 'integer' },
    holdoutProbeCount: { type: 'integer' },
    committed: { type: 'boolean' },
  },
  required: ['specMemo', 'publicProbeCount', 'holdoutProbeCount', 'committed'],
}
const ORACLE = {
  type: 'object',
  properties: {
    goldens: { type: 'integer' },
    quarantined: { type: 'array', items: { type: 'string' } },
    rejected: { type: 'array', items: { type: 'object', properties: { probe: { type: 'string' }, reason: { type: 'string' } }, required: ['probe', 'reason'] } },
    oracleReachable: { type: 'boolean' },
  },
  required: ['goldens', 'quarantined', 'rejected', 'oracleReachable'],
}

// The oracle stage: {oracle} with the final counts, or {stop} with the result that ends the unit.
// which names the probes to register; labels names the two agents, so that a second pass after the
// review is told from the first.
async function oracleStage(area, base, critical, which, labels) {
  const lost = stage => ({ ...base, status: 'lost', stage })
  let oracle = await agent(
    `${read('PROMPT.md §7.2')}${where(area)}
Register ${which} with harness/oracle-request and wait until the goldens are available. Commit the goldens the oracle daemon wrote, without changing them. Report how many goldens were produced, which probes were quarantined, and which were rejected (build error, crash, timeout) with the diagnostic for each. If the oracle cannot be reached, say so; the jobs stay queued.`,
    { label: `${labels.oracle} ${area}`, phase: 'Oracle', schema: ORACLE, ...helperFor(critical) })
  if (!oracle) return { stop: lost(labels.oracle) }
  if (!oracle.oracleReachable) return { stop: { ...base, status: 'waiting-for-oracle' } }
  if (oracle.rejected.length > 0) {
    oracle = await agent(
      `${read('PROMPT.md §7.1, §7.2, and §7.5–7.6')}${where(area)}
The oracle rejected these probes of the area ${area}: ${JSON.stringify(oracle.rejected)}. A build error means the API name or type in the probe is wrong; a crash or timeout is an error in the probe. Fix each probe (and api-docs if a signature was wrong) or discard it, resubmit with harness/oracle-request until every remaining probe has a golden or is quarantined, and commit. Report the final counts; list under rejected only probes you could not repair and therefore deleted.`,
      { label: `${labels.fix} ${area}`, phase: 'Oracle', schema: ORACLE, ...ROLES.spec })
    if (!oracle) return { stop: lost(labels.fix) }
    if (!oracle.oracleReachable) return { stop: { ...base, status: 'waiting-for-oracle' } }
  }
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
cd ${args.shardDir} and run: ${command}. Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line. If it printed a JSON object before that line, set printedJson to true and take four counts from the member "${area}" of its member "areas": publicProbes is public.total, publicWithoutGolden is public.no_golden, holdoutProbes is holdout.total, and holdoutWithoutGolden is holdout.no_golden; a member that is not there counts as 0 (an area without probes has no entry). Report nothing else of the holdout. If it printed no JSON object, set printedJson to false and every count to 0, and put what it printed in detail. Do not edit anything, do not commit, and do not retry.`,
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

// What the spec author reports of the findings in probes and goldens.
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
cd ${args.shardDir} and run: ${command}. Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line. Set failing to the probe ids of the lines of standard output that start, at the first column, with "FAIL " or "TRAP ": the id is the rest of such a line, exactly as printed and in order; an empty list when there is no such line. Lines that start with anything else, the indented lines among them, are not listed. Put the last line that starts with "conform:" in detail. Do not edit anything, do not commit, and do not retry.`,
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

async function baselineArea(item) {
  const area = item.id
  const base = { id: area, module: item.module, reviewers: item.reviewers, baseline: true }
  const lost = stage => ({ ...base, status: 'lost', stage })

  // A retry continues from the commits an earlier run left under the same trailer.
  const held = await commitsOf(area, 'held', 'Spec and probes', item.critical)
  if (held.problem) return { ...lost('commit-check'), ...held.problem }
  let state = { publicProbes: 0, holdoutProbes: 0, withoutGolden: 0 }
  if (held.commits.length > 0) {
    const found = await stateOf(area, item.critical)
    if (found.problem) return { ...lost('state'), ...found.problem }
    state = found.state
  }
  const specDone = state.publicProbes >= 1 && state.holdoutProbes >= 1
  let memo = `the spec memo of the area under docs/spec/${item.module}/`

  if (!specDone) {
    const earlier = held.commits.length > 0
      ? ` An earlier run of this unit left ${held.commits.length} commits in the shard under the same trailer. Continue from what they hold: write only what is missing, and do not write again or rewrite a memo, an api-docs entry, or a probe that is already committed.`
      : ''
    const spec = await agent(
      `${read('PROMPT.md §7.1 and §7.5–7.6')}${where(area)}
Carry out steps 2–4 of PROMPT.md §7.6 for the baseline API area ${area} (PROMPT_AMENDMENTS item 24): the spec memo in docs/spec/, the api-docs entries, the compile probes, and the probes (about 20% of them in conformance/holdout/, at least one). The module ${item.module} has no target in Package.swift, so \`import ${item.module}\` in a probe is the toolchain's module: write no declarations and nothing under Sources/, and do not shape a probe so that it builds or passes on Linux, because the oracle's build decides whether its API names and types are right and the simulator decides its values.${earlier} Do not read implementation bodies. Commit.`,
      { label: `spec ${area}`, phase: 'Spec and probes', schema: SPEC, ...ROLES.spec })
    if (!spec) return lost('spec')
    if (spec.committed !== true && held.commits.length === 0) {
      return { ...lost('spec'), reason: 'the spec author reported that it committed nothing and the unit holds no commit, so the oracle and the reviewer would have no probes' }
    }
    if (spec.publicProbeCount < 1 || spec.holdoutProbeCount < 1) {
      const undone = await revertUnit(area, item.critical)
      return { ...base, status: 'sendback', reason: 'the area has no public probes or no holdout probes', ...undone }
    }
    memo = `spec memo ${spec.specMemo}`
  }

  if (!specDone || state.withoutGolden > 0) {
    const registered = await oracleStage(area, base, item.critical, `every probe of the area ${area} (public and holdout) that has no golden of its present source`, { oracle: 'oracle', fix: 'probe-fix' })
    if (registered.stop) return registered.stop
  }

  // The reviewers read harness/item diff, which is the spec, probe, and golden commits of the unit.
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

  // Probes and goldens are never the fixer's: their findings go to the spec author, and every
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
The review of the baseline API area ${area} (${memo}) found these in its probes and goldens: ${JSON.stringify(probeFindings)}. For every must-fix finding correct the probe or write the one that is missing, and correct the spec memo or the api-docs entry when the same mistake is there, or say under declined why it is not a defect. Correct a probe only so that it observes iOS as the documentation describes, never so that it passes on Linux: a probe that fails there stays failing (PROMPT_AMENDMENTS item 24). Never edit, add, or delete a golden, and delete no probe: the oracle writes the golden of a changed probe again, and it writes again every golden with a must-fix finding of its own whatever you answer, so such a finding is neither counted under fixed nor listed under declined. List under changedProbes the id <Module>/<Area>/<name> of every probe whose source you changed or added, public and holdout, and an empty list when there is none. Commit.`,
      { label: `probe-review ${area}`, phase: 'Fix', schema: PROBE_FIX, ...ROLES.spec })
    if (!repaired) return lost('probe-review')
    if (!Array.isArray(repaired.changedProbes) || !repaired.changedProbes.every(id => typeof id === 'string' && id.startsWith(`${area}/`))) {
      return { ...lost('probe-review'), reason: `the spec author's list of the probes it changed is not a list of probe ids of ${area}, so they cannot be sent to the oracle again` }
    }
    // Every must-fix finding in a probe is fixed or declined with a reason; one that the answer
    // leaves out would reach the merge unanswered.
    const owed = probeFindings.filter(f => f.mustFix === true).length - suspect.length
    if (!count(repaired.fixed) || !Array.isArray(repaired.declined) || repaired.fixed + repaired.declined.length < owed) {
      return { ...lost('probe-review'), reason: `the spec author's answer accounts for fewer than the ${owed} must-fix findings in the probes of ${area} (fixed ${JSON.stringify(repaired.fixed)}, declined ${Array.isArray(repaired.declined) ? repaired.declined.length : JSON.stringify(repaired.declined)}), so the rest would be merged unanswered` }
    }
    fixed += repaired.fixed
    declined = declined.concat(repaired.declined)
    const again = [...new Set(repaired.changedProbes.concat(rewrite))]
    if (again.length > 0) {
      const asked = await oracleStage(area, base, item.critical, `these probes of the area ${area}, each of which was changed after the review, so that its golden is of an earlier source, or has a golden that the review found not to be the oracle's, so that the oracle writes every one of these goldens again: ${JSON.stringify(again)}`, { oracle: 'oracle-again', fix: 'probe-refix' })
      if (asked.stop) return asked.stop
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

const results = await pipeline(args.items, async item => {
  if (item.baseline !== undefined && typeof item.baseline !== 'boolean') {
    return { id: item.id, module: item.module, reviewers: item.reviewers, status: 'lost', stage: 'arguments', reason: `baseline must be true or false as tools/next-work prints it, and it is ${JSON.stringify(item.baseline)}` }
  }
  if (item.baseline === true) return baselineArea(item)
  const area = item.id
  const base = { id: area, module: item.module, reviewers: item.reviewers }
  const lost = stage => ({ ...base, status: 'lost', stage })

  const spec = await agent(
    `${read('PROMPT.md §7.1 and §7.5–7.6')}${where(area)}
Carry out steps 2–4 of PROMPT.md §7.6 for the API area ${area}: the spec memo in docs/spec/, the api-docs entries, the public declarations with nashiUnimplemented("<Type.member>") bodies, the compile probes, and the probes (about 20% of them in conformance/holdout/, at least one). Do not read implementation bodies. Check that the declarations build with harness/build-request. Commit.`,
    { label: `spec ${area}`, phase: 'Spec and probes', schema: SPEC, ...ROLES.spec })
  if (!spec) return lost('spec')
  if (spec.committed !== true) {
    // On a retry the spec of an earlier run is already committed; only a unit without any commit has
    // nothing for the oracle and the implementer.
    const held = await commitsOf(area, 'spec', 'Spec and probes', item.critical)
    if (held.problem) return { ...lost('spec'), ...held.problem }
    if (held.commits.length === 0) {
      return { ...lost('spec'), reason: 'the spec author reported that it committed nothing and the unit holds no commit, so the oracle and the implementer would have no probes' }
    }
  }
  if (spec.publicProbeCount < 1 || spec.holdoutProbeCount < 1) {
    const undone = await revertUnit(area, item.critical)
    return { ...base, status: 'sendback', reason: 'the area has no public probes or no holdout probes', ...undone }
  }

  const registered = await oracleStage(area, base, item.critical, `every new probe of the area ${area} (public and holdout)`, { oracle: 'oracle', fix: 'probe-fix' })
  if (registered.stop) return registered.stop

  // Listed after the spec and oracle stages, whose commits carry the same trailer as the implementer's.
  const before = await commitsOf(area, 'before', 'Implement', item.critical)
  if (before.problem) return { ...lost('commit-check'), ...before.problem }
  const done = await agent(
    `${read('PROMPT.md §2.3 and §7.6')}${where(area)}
Carry out step 6 of PROMPT.md §7.6 for the API area ${area}: implement until every public probe passes (make conform FILTER=${area}). The spec memo is ${spec.specMemo}. Do not read conformance/holdout/ or conformance/goldens/_holdout/, and do not change probes or goldens. Commit.`,
    { label: `impl ${area}`, phase: 'Implement', schema: WORK, ...implementerFor(item.critical) })
  if (!done) return lost('implement')
  const nothing = await nothingToReview(area, done, before.commits, false, item.critical)
  if (nothing) return { ...base, status: 'lost', ...nothing }

  const scope = `the API area ${area}: its implementation and tests in the module ${item.module}, its spec memo, its api-docs entries, and the other files the commits of this unit already touch, but never a probe or a golden`
  const reviewed = await reviewAndFix(area, `the API area ${area} (spec memo ${spec.specMemo})`, scope, item.critical, item.reviewers,
    `make conform HOLDOUT=1 FILTER=${area}, and if a fuzzer for the module ${item.module} exists under fuzz/, 10,000 fuzz cases`)
  if (!reviewed) return lost('review')

  return finish(area, { ...base, findings: reviewed.findings, secondReviewerNewDefects: reviewed.verdict.secondReviewerNewDefects, outOfScope: reviewed.verdict.outOfScope }, item.critical, item.reviewers, area)
})

return results.map((r, i) => r || { id: args.items[i].id, status: 'lost', stage: 'unknown' })
