export const meta = {
  name: 'compile-fix',
  description: 'Build errors grouped by file: fix, review, rebuild with the build daemon; stops after two rounds without progress',
  whenToUse: 'When the build is broken. args: {milestone, shardDir, id, critical, reviewers, files: [{file, errors}]}; id names this run, e.g. compile-fix-12. Result statuses: queued (the unit passed review and is a request of harness/merge-daemon, named by requestId: nothing is recorded until the result of the daemon, harness/state/merge-results/<requestId>.json, is there, whose status is merged, sendback, refused, or lost as described here, with reverted and revertProblem in a sendback, which the daemon reverted, and which is recorded as harness/CYCLE.md step 7 says); merged; sendback (judged and failed, counts as a failure, and reverted: when the result has reverted false, harness/item revert is not known to have succeeded, the commits of the unit may still be in the shard, and the item must not run again until what revertProblem says has been done there); lost (an agent gave no usable answer: not judged, the item stays queued); refused (harness/merge-request refused the unit without judging it: its commits stay in the shard, it is not a failure and never recorded as merged, and running the workflow again does not clear it: follow harness/CYCLE.md step 7).',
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
  },
  required: ['fixed', 'declined', 'secondReviewerNewDefects'],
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

// Adversarial review of the unit's own commits (headcount per PROMPT.md 4.4.2), adjudication when
// two reviewers disagree, then the fix. Returns {findings, verdict}, or null when an agent was lost.
async function reviewAndFix(unit, what, critical, reviewerCount, judgeCommand) {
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
Apply the review findings for ${what}: ${JSON.stringify(findings)}. Fix every must-fix finding, or say why it is not a defect. ${reviews.length === 2 ? `Reviewer 1 had reported: ${JSON.stringify(reviews[0].filter(f => f.mustFix).map(f => f.problem))}. For secondReviewerNewDefects, count the real defects among the findings above that reviewer 1 had not reported.` : 'Report 0 for secondReviewerNewDefects.'} Then run ${judgeCommand} and commit.`,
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

// What harness/step rebuild prints of `harness/build-request --json`: its exit status (0 built, 1 tests
// failed, 3 build failed, 4 the daemon did not answer) and its error diagnostics grouped by file.
const ERRORS = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer' },
    errorCount: { type: 'integer' },
    files: { type: 'array', items: { type: 'object', properties: { file: { type: 'string' }, errors: { type: 'array', items: { type: 'string' } } }, required: ['file', 'errors'] } },
    detail: { type: 'string' },
    pending: { type: 'boolean' },
    run: { type: 'string' },
  },
  required: ['exitStatus', 'errorCount', 'files'],
}

const unit = args.id
let files = args.files
let count = files.reduce((n, f) => n + f.errors.length, 0)
let stalled = 0
let round = 0
const history = [count]
const findings = []
let secondReviewerNewDefects = 0
while (count > 0 && stalled < 2) {
  round += 1
  const fixes = await parallel(files.map(f => () =>
    agent(
      `${read('PROMPT.md §2.3')}${where(unit)}
Fix the build errors in ${f.file} (round ${round}): ${JSON.stringify(f.errors)}. Edit only this file; if the cause is a declaration missing from another file, do not edit that file, and say so in the summary. An API that is not implemented gets a declaration whose body is nashiUnimplemented("<Type.member>"), never a silent stub. Do not build; the rebuild follows. Commit.`,
      { label: `fix ${f.file}`, phase: 'Implement', schema: WORK, ...implementerFor(args.critical) })))
  if (fixes.some(f => !f)) return { id: unit, status: 'lost', stage: 'implement', history }
  const reviewed = await reviewAndFix(unit, `the build fixes of round ${round} (review only the commits added since the previous round)`, args.critical, args.reviewers, 'harness/build-request')
  if (!reviewed) return { id: unit, status: 'lost', stage: 'review', history }
  findings.push(...reviewed.findings)
  secondReviewerNewDefects += reviewed.verdict.secondReviewerNewDefects
  const rebuilt = await step('rebuild', { label: `rebuild ${round}`, phase: 'Judge', schema: ERRORS }, args.critical)
  if (!rebuilt) return { id: unit, status: 'lost', stage: 'rebuild', history }
  // Only a build that ran decides: a failed build without an error diagnostic is no count of errors.
  const built = rebuilt.exitStatus === 0 || rebuilt.exitStatus === 1 || (rebuilt.exitStatus === 3 && rebuilt.errorCount > 0)
  if (!built || !Number.isInteger(rebuilt.errorCount) || !Array.isArray(rebuilt.files) || (rebuilt.exitStatus !== 3 && rebuilt.errorCount > 0)) {
    const detail = typeof rebuilt.detail === 'string' && rebuilt.detail ? { detail: rebuilt.detail } : {}
    return { id: unit, status: 'lost', stage: 'rebuild', history, reason: `harness/build-request gave no count of errors (exit status ${JSON.stringify(rebuilt.exitStatus)}, ${JSON.stringify(rebuilt.errorCount)} errors)`, ...detail }
  }
  stalled = rebuilt.errorCount < count ? 0 : stalled + 1
  count = rebuilt.errorCount
  files = rebuilt.files
  history.push(count)
}
const base = { id: unit, history, findings, secondReviewerNewDefects, reviewers: args.reviewers }
if (count > 0) {
  const undone = await revertUnit(unit, args.critical)
  return { ...base, status: 'sendback', reason: 'no progress for two consecutive rounds', remainingErrors: count, files, ...undone }
}
return finish(unit, base, args.critical, args.reviewers, null)
