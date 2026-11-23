export const meta = {
  name: 'compile-fix',
  description: 'Build errors grouped by file: fix, review, rebuild with the build daemon; stops after two rounds without progress',
  whenToUse: 'When the build is broken. args: {milestone, shardDir, critical, reviewers, files: [{file, errors}]}.',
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

const ERRORS = {
  type: 'object',
  properties: {
    errorCount: { type: 'integer' },
    files: { type: 'array', items: { type: 'object', properties: { file: { type: 'string' }, errors: { type: 'array', items: { type: 'string' } } }, required: ['file', 'errors'] } },
  },
  required: ['errorCount', 'files'],
}

let files = args.files
let count = files.reduce((n, f) => n + f.errors.length, 0)
let stalled = 0
let round = 0
const history = [count]
while (count > 0 && stalled < 2) {
  round += 1
  await parallel(files.map(f => () =>
    agent(
      `${read('PROMPT.md §2.3')}${where}
Fix the build errors in ${f.file} (round ${round}): ${JSON.stringify(f.errors)}. Edit only this file unless a declaration it needs is missing elsewhere. An API that is not implemented gets a declaration whose body is nashiUnimplemented(), never a silent stub. Do not build; the rebuild follows. Commit and report the commit hashes.`,
      { label: `fix ${f.file}`, phase: 'Implement', schema: WORK, ...(args.critical ? ROLES.implementerCritical : ROLES.implementer) })))
  const rebuilt = await agent(
    `${read('PROMPT.md §4.5')}${where}
Run harness/build-request --json (round ${round}) and report the number of errors and the error messages grouped by file. Do not edit anything.`,
    { label: `rebuild ${round}`, phase: 'Judge', schema: ERRORS, ...ROLES.helper })
  if (!rebuilt) break
  stalled = rebuilt.errorCount < count ? 0 : stalled + 1
  count = rebuilt.errorCount
  files = rebuilt.files
  history.push(count)
}
if (count > 0) return { status: 'failed', stage: 'build', remainingErrors: count, history, files }

const reviewed = await reviewAndFix('compile-fix', 'the build fixes', args.critical, args.reviewers, 'make check')
if (!reviewed) return { status: 'failed', stage: 'review', history }
const end = await judgeAndMerge('compile-fix', 'make check')
return { history, findings: reviewed.findings, secondReviewerNewDefects: reviewed.verdict.secondReviewerNewDefects, ...end }
