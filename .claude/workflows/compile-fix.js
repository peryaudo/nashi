export const meta = {
  name: 'compile-fix',
  description: 'Build errors grouped by file: fix, review, rebuild with the build daemon; stops after two rounds without progress',
  whenToUse: 'When the build is broken. args: {milestone, shardDir, id, critical, reviewers, files: [{file, errors}]}; id names this run, e.g. compile-fix-12. Result statuses: merged; sendback (judged and failed: reverted, counts as a failure); lost (an agent gave no usable answer: not judged, the item stays queued); refused (harness/merge-request refused the unit without judging it: its commits stay in the shard, it is not a failure and never recorded as merged, and running the workflow again does not clear it: follow harness/CYCLE.md step 7).',
  phases: [{ title: 'Implement' }, { title: 'Review' }, { title: 'Fix' }, { title: 'Judge' }],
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
  },
  required: ['fixed', 'declined', 'secondReviewerNewDefects'],
}
// The fields harness/merge-request --json prints, relayed by a helper; printedJson tells whether it
// printed a result at all.
const MERGE = {
  type: 'object',
  properties: {
    printedJson: { type: 'boolean', description: 'false when harness/merge-request printed no JSON object (it crashed, was killed, or rejected its arguments)' },
    merged: { type: 'boolean' },
    status: { type: 'string', enum: ['merged', 'sendback', 'lost'] },
    judged: { type: 'boolean' },
    reason: { type: 'string' },
    detail: { type: 'string' },
  },
  required: ['printedJson', 'merged', 'status', 'judged', 'reason'],
}
// What harness/merge-request puts in front of every reason of a result no judge decided.
const NOT_JUDGED = 'not judged (lost): '
const refusal = merge => merge.status === 'lost' && merge.merged === false && merge.judged === false && merge.reason.startsWith(NOT_JUDGED)
// Only a printed result that agrees with itself counts. merged and sendback are the judges' verdicts;
// refused is merge-request's own refusal to judge; anything else is a helper that relayed nothing
// usable, which is lost (PROMPT_AMENDMENTS item 17). No field of the report other than the three
// that merge-request prints decides the outcome.
function outcomeOf(merge) {
  if (!merge || merge.printedJson !== true) return 'lost'
  if (merge.status === 'merged' && merge.merged === true && merge.judged === true) return 'merged'
  if (merge.status === 'sendback' && merge.merged === false && merge.judged === true) return 'sendback'
  if (refusal(merge)) return 'refused'
  return 'lost'
}
function unmerged(merge) {
  if (!merge) return { reason: 'the merge helper gave no answer' }
  let reason = merge.reason
  if (merge.printedJson !== true) reason = `harness/merge-request printed no result: ${merge.reason}`
  else if (!refusal(merge)) reason = `the merge helper's report contradicts itself (merged ${merge.merged}, status ${merge.status}, judged ${merge.judged}): ${merge.reason}`
  return merge.detail ? { reason, detail: merge.detail } : { reason }
}
const DONE = { type: 'object', properties: { ok: { type: 'boolean' }, detail: { type: 'string' } }, required: ['ok'] }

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

// The merge queue is the judge: it replays only this unit's commits onto main, runs make check
// (and the conformance gate for an area), and fast-forwards main only if everything passes.
async function mergeUnit(unit, critical, reviewerCount, area) {
  const merge = await agent(
    `${read('PROMPT.md §4.5')}
cd ${args.shardDir} and run: harness/merge-request --item ${unit} --reviewers ${reviewerCount}${area ? ` --area ${area}` : ''} --json. If it printed a JSON object, set printedJson to true and report merged, status, judged, reason, and detail exactly as that JSON printed them, changing and judging nothing. If it printed no JSON object, set printedJson to false, merged and judged to false, status to lost, and reason to what it printed instead. Do not edit anything and do not retry.`,
    { label: `merge ${unit}`, phase: 'Judge', schema: MERGE, ...helperFor(critical) })
  return merge
}

// A unit that did not reach main must not leak into other units of the shard.
async function revertUnit(unit, critical) {
  await agent(
    `${read('PROMPT.md §2.4')}
cd ${args.shardDir} and run: harness/item revert ${unit}. Report whether it succeeded. Do not use any other git command.`,
    { label: `revert ${unit}`, phase: 'Judge', schema: DONE, ...helperFor(critical) })
}

// Statuses: merged | sendback (judged and failed: reverted, next round gets 2 reviewers) | lost (an
// agent died, hit a limit, or relayed nothing usable: the item goes back on the queue without
// counting as a failure) | refused (harness/merge-request refused the unit without judging it: the
// commits stay in the shard, and the supervisor clears the cause and bounds the retries by
// harness/CYCLE.md step 7, because running this workflow again cannot) | waiting-for-oracle.
// A unit is reverted only when a judge failed it.
async function finish(unit, base, critical, reviewerCount, area) {
  const merge = await mergeUnit(unit, critical, reviewerCount, area)
  const outcome = outcomeOf(merge)
  if (outcome === 'merged') return { ...base, status: 'merged' }
  if (outcome === 'sendback') {
    await revertUnit(unit, critical)
    return { ...base, status: 'sendback', reason: merge.reason, detail: merge.detail }
  }
  if (outcome === 'refused') return { ...base, status: 'refused', stage: 'merge', ...unmerged(merge) }
  return { ...base, status: 'lost', stage: 'merge', ...unmerged(merge) }
}

const ERRORS = {
  type: 'object',
  properties: {
    errorCount: { type: 'integer' },
    files: { type: 'array', items: { type: 'object', properties: { file: { type: 'string' }, errors: { type: 'array', items: { type: 'string' } } }, required: ['file', 'errors'] } },
  },
  required: ['errorCount', 'files'],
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
  const rebuilt = await agent(
    `${read('PROMPT.md §4.5')}
cd ${args.shardDir} and run harness/build-request --json (round ${round}). Report the number of errors and the error messages grouped by file. Do not edit anything.`,
    { label: `rebuild ${round}`, phase: 'Judge', schema: ERRORS, ...helperFor(args.critical) })
  if (!rebuilt) return { id: unit, status: 'lost', stage: 'rebuild', history }
  stalled = rebuilt.errorCount < count ? 0 : stalled + 1
  count = rebuilt.errorCount
  files = rebuilt.files
  history.push(count)
}
const base = { id: unit, history, findings, secondReviewerNewDefects, reviewers: args.reviewers }
if (count > 0) {
  await revertUnit(unit, args.critical)
  return { ...base, status: 'sendback', reason: 'no progress for two consecutive rounds', remainingErrors: count, files }
}
return finish(unit, base, args.critical, args.reviewers, null)
