export const meta = {
  name: 'burndown',
  description: 'Failing probes grouped by root cause: identify the cause, fix, adversarial review, judge',
  whenToUse: 'When make check is broken or probes fail. args: {milestone, shardDir, groups: [{id, module, area, probes, hint, critical, reviewers}]}; area is the conformance filter that must pass, omitted when only make check is at stake. A result that reached the fixer carries outOfScope: the must-fix findings whose file lies outside the unit, reported and left unfixed (queue each as its own item). Result statuses: queued (the unit passed review and is a request of harness/merge-daemon, named by requestId: nothing is recorded until the result of the daemon, harness/state/merge-results/<requestId>.json, is there, whose status is merged, sendback, refused, or lost as described here, with reverted and revertProblem in a sendback, which the daemon reverted, and which is recorded as harness/CYCLE.md step 7 says); merged; sendback (judged and failed, counts as a failure, and reverted: when the result has reverted false, harness/item revert is not known to have succeeded, the commits of the unit may still be in the shard, and the item must not run again until what revertProblem says has been done there); lost (an agent gave no usable answer, or the implementer left no commit for the reviewers to read: not judged, the item stays queued); refused (harness/merge-request refused the unit without judging it: its commits stay in the shard, it is not a failure and never recorded as merged, and running the workflow again does not clear it: follow harness/CYCLE.md step 7).',
  phases: [{ title: 'Implement' }, { title: 'Review' }, { title: 'Fix' }, { title: 'Judge' }],
}

const FABLE = 'claude-fable-5-2'
const OPUS = 'claude-opus-5-5'
const SONNET = 'claude-sonnet-5-5'
const ROLES = {
  spec: { model: FABLE, agentType: 'nashi-spec-author' },
  implementer: { model: OPUS, agentType: 'nashi-implementer' },
  implementerCritical: { model: OPUS, agentType: 'nashi-implementer-critical' },
  reviewer: { model: FABLE, agentType: 'nashi-reviewer' },
  adjudicator: { model: FABLE, agentType: 'nashi-adjudicator' },
  fixer: { model: OPUS, agentType: 'nashi-fixer' },
  fixerCritical: { model: OPUS, agentType: 'nashi-fixer-critical' },
  helper: { model: SONNET, agentType: 'nashi-helper' },
  helperCritical: { model: SONNET, agentType: 'nashi-helper-critical' },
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
// The rules area-loop states to its implementer (ADR-0063): the fuzz groups of M3 are fixed here,
// and their reviews found the same kinds of defect as the reviews of the areas.
const IMPL_RULES = ' Three rules of RULEBOOK.md that the reviews of Combine kept finding broken (ADR-0063) decide whether the unit passes review, so check each before you commit. R64: trap on the precondition the memo states under "Ended the process" and on nothing narrower or wider, never in a state, on a thread, or at a call that no recorded sequence reached. R69: before a call that hands control to code the unit does not own, leave the state and the counted demand as a call back into the unit from inside it needs them. R70: write as an answer from the oracle only what the cited golden records.'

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
// A helper runs the one command it is given and returns the JSON line it printed unchanged
// (PROMPT_AMENDMENTS item 37 (b), (c)): harness/step decides what the output of a command means, and
// the workflow branches on the parsed line. A step that runs long prints "pending" with the name of
// its run, and another helper is given `harness/step wait <run>`, at most STEP_ROUNDS times.
const STEP_ROUNDS = 500
const STEP_RUN = /^[A-Za-z0-9_.-]+$/
const stepPrompt = command => `Run this one command with the Bash tool and a timeout of 600000 ms, and nothing else: cd ${args.shardDir} && harness/step ${command}
Return the one JSON line it prints as your answer, unchanged.`
async function step(command, options, critical) {
  const ask = (text, label) => agent(stepPrompt(text), { label, phase: options.phase, schema: options.schema, effort: 'low', ...helperFor(critical) })
  let answer = await ask(command, options.label)
  for (let round = 1; answer && answer.pending === true && round <= STEP_ROUNDS; round += 1) {
    if (typeof answer.run !== 'string' || !STEP_RUN.test(answer.run)) return null
    answer = await ask(`wait ${answer.run}`, `${options.label} wait${round}`)
  }
  return answer && answer.pending !== true ? answer : null
}
// What harness/step queue-merge prints: whether the unit is now a request of harness/merge-daemon, and its id.
const QUEUED = {
  type: 'object',
  properties: { queued: { type: 'boolean' }, requestId: { type: 'string' }, reason: { type: 'string' } },
  required: ['queued', 'requestId'],
}
const REQUEST_ID = /^[0-9]{6}-[A-Za-z0-9_.+-]+$/
// The merge daemon is the judge (PROMPT_AMENDMENTS item 37 (a)): it runs harness/merge-request for each
// request in order, reverts a unit that is sent back, and writes the result as one JSON file
// (harness/state/merge-results/<requestId>.json), which harness/CYCLE.md step 7 records. The workflow
// ends when its unit is queued. A helper without an answer is asked once more: a unit that is already
// queued gets the id of its request again.
async function queueUnit(unit, critical, reviewerCount, area, baseline) {
  const command = `queue-merge --item ${unit} --reviewers ${reviewerCount}${area ? ` --area ${area}` : ''}${baseline ? ' --baseline' : ''}`
  return (await step(command, { label: `merge ${unit}`, phase: 'Judge', schema: QUEUED }, critical))
    || (await step(command, { label: `merge-again ${unit}`, phase: 'Judge', schema: QUEUED }, critical))
}
function queuedOutcome(queued, base) {
  if (queued && queued.queued === true && typeof queued.requestId === 'string' && REQUEST_ID.test(queued.requestId)) {
    return { ...base, status: 'queued', requestId: queued.requestId }
  }
  const why = !queued ? 'the helper that queues the unit for harness/merge-daemon gave no answer'
    : queued.queued === true ? `harness/step queue-merge was relayed as queueing the unit under ${JSON.stringify(queued.requestId)}, which is no request id`
      : `harness/step queue-merge did not queue the unit: ${typeof queued.reason === 'string' ? queued.reason : 'no reason given'}`
  return { ...base, status: 'lost', stage: 'merge', reason: `${why}; harness/merge-daemon --status shows whether a request of the unit is queued all the same` }
}
// What harness/step revert prints: the exit status of harness/item revert and what it printed.
const REVERT = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the exit status of harness/item revert' },
    detail: { type: 'string' },
  },
  required: ['exitStatus'],
}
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
// What harness/step commits prints: the exit status of `harness/item commits <unit>` and the names it
// printed, so that a failure of harness/item is never read as a unit without commits.
const COMMITS = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the exit status of harness/item commits, -1 when harness/step could not read what it printed' },
    commits: { type: 'array', items: { type: 'string' }, description: 'the commit names harness/item printed, in order' },
    detail: { type: 'string' },
  },
  required: ['exitStatus', 'commits'],
}

// The unmerged commits of the shard that carry the unit's trailer: {commits, detail}, or {problem}
// with the reason of a lost unit when the list could not be had. when names the moment for the label.
async function commitsOf(unit, when, phase, critical) {
  const listed = await step(`commits ${unit}`, { label: `commits ${when} ${unit}`, phase, schema: COMMITS }, critical)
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

// A unit that did not reach main must not leak into other units of the shard. Returns what
// revertOutcome says of the revert, for the result of the unit.
async function revertUnit(unit, critical) {
  const answer = await step(`revert ${unit}`, { label: `revert ${unit}`, phase: 'Judge', schema: REVERT }, critical)
  return revertOutcome(unit, answer)
}

// Statuses: queued (the unit passed review and is a request of harness/merge-daemon, whose result is
// merged, sendback, refused, or lost) | lost (an agent died, hit a limit, or relayed nothing usable:
// the item goes back on the queue without counting as a failure), and the statuses of the stages
// before the merge. A unit is reverted only when a judge failed it, and the result says whether the
// revert succeeded: before the merge here, after it by the daemon.
async function finish(unit, base, critical, reviewerCount, area) {
  return queuedOutcome(await queueUnit(unit, critical, reviewerCount, area), base)
}

const results = await pipeline(args.groups, async group => {
  const base = { id: group.id, module: group.module, reviewers: group.reviewers }
  const judgeCommand = group.area ? `make check, then make conform HOLDOUT=1 FILTER=${group.area}` : 'make check'
  const before = await commitsOf(group.id, 'before', 'Implement', group.critical)
  if (before.problem) return { ...base, status: 'lost', stage: 'commit-check', ...before.problem }
  const done = await agent(
    `${read('PROMPT.md §2.3 and §7.6')}${where(group.id)}
The following fail and are believed to share one root cause (group ${group.id}): ${JSON.stringify(group.probes || [])}. Hint: ${group.hint || 'none'}. Identify the root cause first and state it. Then fix the implementation, never the probes or goldens, and never by special-casing the failing inputs. Do not read conformance/holdout/; for holdout failures you are told only the area name.${IMPL_RULES} Commit.`,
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
