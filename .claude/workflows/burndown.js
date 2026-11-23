export const meta = {
  name: 'burndown',
  description: 'Failing probes grouped by root cause: identify the cause, fix, adversarial review, judge',
  whenToUse: 'When make check is broken or probes fail. args: {milestone, shardDir, groups: [{id, module, probes, hint, critical, reviewers}]}.',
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
  ruleAmend: { model: FABLE, agentType: 'nashi-rule-amend' },
}

const read = sections => `First read \`CLAUDE.md\`, then read the designated sections: ${sections}. Also read \`RULEBOOK.md\`.\n`
const where = `Work only inside the shard worktree ${args.shardDir} (cd there first). Commit your files by explicit path with messages starting "[${args.milestone}][<module>] ".\n`

const WORK = {
  type: 'object',
  properties: { commits: { type: 'array', items: { type: 'string' } }, summary: { type: 'string' }, rootCause: { type: 'string' } },
  required: ['commits', 'summary'],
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
          kind: { type: 'string', description: 'short category, e.g. boundary-case, special-casing, silent-stub, spec-mismatch' },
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
    secondReviewerNewDefects: { type: 'integer', description: 'must-fix defects that only reviewer 2 reported and that were real' },
    commits: { type: 'array', items: { type: 'string' } },
  },
  required: ['fixed', 'declined', 'secondReviewerNewDefects', 'commits'],
}
const JUDGE = {
  type: 'object',
  properties: { ok: { type: 'boolean' }, detail: { type: 'string' }, remaining: { type: 'integer' } },
  required: ['ok', 'detail'],
}
const MERGE = {
  type: 'object',
  properties: { merged: { type: 'boolean' }, reason: { type: 'string' } },
  required: ['merged', 'reason'],
}

// Adversarial review (headcount per PROMPT.md 4.4.2), adjudication on disagreement, then the fix.
// Returns {findings, verdict} or null when an agent was lost.
async function reviewAndFix(unit, what, critical, reviewerCount, judgeCommand) {
  const diff = `git -C ${args.shardDir} diff main...HEAD`
  const reviewers = reviewerCount === 2 ? [1, 2] : [1]
  const reviews = (await parallel(reviewers.map(n => () =>
    agent(
      `${read('PROMPT.md §2.3 and §4.4')}
Review the change for ${what}. Obtain the diff with: ${diff}. Read only the diff and the files it touches. Assume this change is wrong, and enumerate bugs and §2.3 violations. Do not fix anything.`,
      { label: `review${n} ${unit}`, phase: 'Review', schema: FINDINGS, ...ROLES.reviewer })))).map(r => (r ? r.findings : null))
  if (reviews.some(r => r === null)) return null
  let findings = reviews.flat()
  if (reviews.length === 2 && reviews[0].some(f => f.mustFix) !== reviews[1].some(f => f.mustFix)) {
    const ruling = await agent(
      `${read('PROMPT.md §2.3 and §4.4')}
Two reviewers disagree about the change for ${what} (diff: ${diff}). Reviewer 1: ${JSON.stringify(reviews[0])}. Reviewer 2: ${JSON.stringify(reviews[1])}. Decide for each must-fix finding whether it is a real defect, and return the findings with mustFix set to your ruling.`,
      { label: `adjudicate ${unit}`, phase: 'Review', schema: FINDINGS, ...ROLES.adjudicator })
    if (!ruling) return null
    findings = ruling.findings
  }
  const verdict = await agent(
    `${read('PROMPT.md §2.3 and §7.4')}${where}
Apply the review findings for ${what}: ${JSON.stringify(findings)}. Fix every must-fix finding, or say why it is not a defect. ${reviews.length === 2 ? `Reviewer 2 alone reported: ${JSON.stringify(reviews[1].filter(f => f.mustFix))}; count how many of those were real defects that reviewer 1 had not reported.` : 'Report 0 for secondReviewerNewDefects.'} Then run ${judgeCommand} and commit.`,
    { label: `fix ${unit}`, phase: 'Fix', schema: VERDICT, ...(critical ? ROLES.fixerCritical : ROLES.fixer) })
  return verdict ? { findings, verdict } : null
}

async function judgeAndMerge(unit, judgeCommand) {
  const judged = await agent(
    `${read('PROMPT.md §7.3 and §7.4')}${where}
Judge ${unit}. Run ${judgeCommand} and report exactly whether everything passed, with the failing lines if not. Do not edit anything.`,
    { label: `judge ${unit}`, phase: 'Judge', schema: JUDGE, ...ROLES.helper })
  if (!judged || !judged.ok) return { status: 'failed', stage: 'judge', judged }
  const merge = await agent(
    `${read('PROMPT.md §4.5')}
cd ${args.shardDir} and run harness/merge-request --json. Report whether it merged and the reason given.`,
    { label: `merge ${unit}`, phase: 'Judge', schema: MERGE, ...ROLES.helper })
  return { status: merge && merge.merged ? 'merged' : 'merge-rejected', reason: merge ? merge.reason : 'no answer', judged }
}

const results = await pipeline(args.groups, async group => {
  const what = `the failure group ${group.id}`
  const judgeCommand = group.probes && group.probes.length > 0
    ? `make check, then make conform HOLDOUT=1 FILTER=${group.id}`
    : 'make check'
  const done = await agent(
    `${read('PROMPT.md §2.3 and §7.6')}${where}
The following fail and are believed to share one root cause (group ${group.id}): ${JSON.stringify(group.probes || [])}. Hint: ${group.hint || 'none'}. Identify the root cause first and state it. Then fix the implementation, never the probes or goldens, and never by special-casing the failing inputs. Do not read conformance/holdout/; for holdout failures you are told only the area name. Commit and report the commit hashes and the root cause.`,
    { label: `fix ${group.id}`, phase: 'Implement', schema: WORK, ...(group.critical ? ROLES.implementerCritical : ROLES.implementer) })
  if (!done) return { id: group.id, status: 'failed', stage: 'implement' }
  const reviewed = await reviewAndFix(group.id, what, group.critical, group.reviewers, judgeCommand)
  if (!reviewed) return { id: group.id, status: 'failed', stage: 'review' }
  const end = await judgeAndMerge(group.id, judgeCommand)
  return { id: group.id, module: group.module, rootCause: done.rootCause, sampled: !!group.sampled, findings: reviewed.findings, secondReviewerNewDefects: reviewed.verdict.secondReviewerNewDefects, ...end }
})

return results.map((r, i) => r || { id: args.groups[i].id, status: 'failed', stage: 'unknown' })
