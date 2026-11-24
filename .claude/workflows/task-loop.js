export const meta = {
  name: 'task-loop',
  description: 'Infrastructure task: implement, adversarial review, fix, judge with make check, merge',
  whenToUse: 'For BACKLOG items of kind task (judges, harness, tools). args: {milestone, shardDir, items: [{id, module, description, paths, critical, reviewers}]}. A result that reached the fixer carries outOfScope: the must-fix findings whose file lies outside the unit, reported and left unfixed (queue each as its own item). Result statuses: merged; sendback (judged and failed: reverted, counts as a failure); lost (an agent gave no usable answer, or the implementer left no commit for the reviewers to read: not judged, the item stays queued); refused (harness/merge-request refused the unit without judging it: its commits stay in the shard, it is not a failure and never recorded as merged, and running the workflow again does not clear it: follow harness/CYCLE.md step 7).',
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
    outOfScope: {
      type: 'array',
      description: 'must-fix findings left unfixed because their file lies outside the unit; never dropped, never counted in fixed',
      items: { type: 'object', properties: { file: { type: 'string' }, problem: { type: 'string' }, needed: { type: 'string' } }, required: ['file', 'problem'] },
    },
  },
  required: ['fixed', 'declined', 'secondReviewerNewDefects', 'outOfScope'],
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
// What `harness/item diff <unit> | wc -c` printed, relayed by a helper.
const DIFF = {
  type: 'object',
  properties: {
    counted: { type: 'boolean', description: 'true only when the last line the command printed on standard output is one non-negative integer' },
    diffBytes: { type: 'integer' },
    detail: { type: 'string' },
  },
  required: ['counted', 'diffBytes'],
}

// Reviewers are given harness/item diff and nothing else, so a unit without one is stopped before
// review: null when there is a diff to review, otherwise the stage and the reason of a lost unit
// (PROMPT_AMENDMENTS item 17). Only a positive byte count that the command itself printed lets the
// unit through.
async function nothingToReview(unit, done, critical) {
  if (done.committed !== true) {
    return { stage: 'implement', reason: 'the implementer reported that it committed nothing, so there is no diff to review', detail: done.summary }
  }
  const check = await agent(
    `${read('PROMPT.md §4.5')}
cd ${args.shardDir} and run: harness/item diff ${unit} | wc -c. If the last line it printed on standard output is one non-negative integer, set counted to true and diffBytes to that integer; otherwise set counted to false and diffBytes to 0. Put anything else it printed (harness/item says so when the unit has no commits) in detail. Do not edit anything, do not commit, and do not retry.`,
    { label: `diff ${unit}`, phase: 'Review', schema: DIFF, ...helperFor(critical) })
  const stage = 'commit-check'
  if (!check) return { stage, reason: 'the helper that measures harness/item diff gave no answer' }
  const detail = check.detail ? { detail: check.detail } : {}
  if (check.counted !== true || !Number.isInteger(check.diffBytes) || check.diffBytes < 0) {
    return { stage, reason: `harness/item diff ${unit} | wc -c printed no byte count`, ...detail }
  }
  if (check.diffBytes === 0) {
    return { stage, reason: `harness/item diff ${unit} is empty: no unmerged commit of the shard carries the trailer "Item: ${unit}"`, ...detail }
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

const results = await pipeline(args.items, async item => {
  const base = { id: item.id, module: item.module, reviewers: item.reviewers }
  const done = await agent(
    `${read('PROMPT.md §2.3' + (item.critical ? ' and §4.4.2' : ''))}${where(item.id)}
Carry out the task ${item.id}: ${item.description}. The files it may touch: ${(item.paths || []).join(', ') || 'as the task requires'}. Find the governing requirements in PROMPT.md (search it for the names involved) and satisfy them. Write tests that would fail if the work were wrong, wire them into make check, and make sure make check passes. Commit.`,
    { label: `impl ${item.id}`, phase: 'Implement', schema: WORK, ...implementerFor(item.critical) })
  if (!done) return { ...base, status: 'lost', stage: 'implement' }
  const nothing = await nothingToReview(item.id, done, item.critical)
  if (nothing) return { ...base, status: 'lost', ...nothing }
  const scope = (item.paths || []).length > 0
    ? `the paths of the task (${item.paths.join(', ')}) and the tests of that work`
    : 'the files the commits of this unit already touch'
  const reviewed = await reviewAndFix(item.id, `the task ${item.id}: ${item.description}`, scope, item.critical, item.reviewers, 'make check')
  if (!reviewed) return { ...base, status: 'lost', stage: 'review' }
  return finish(item.id, { ...base, findings: reviewed.findings, secondReviewerNewDefects: reviewed.verdict.secondReviewerNewDefects, outOfScope: reviewed.verdict.outOfScope }, item.critical, item.reviewers, null)
})

return results.map((r, i) => r || { id: args.items[i].id, status: 'lost', stage: 'unknown' })
