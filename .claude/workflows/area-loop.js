export const meta = {
  name: 'area-loop',
  description: 'Spec, probes, oracle, implement, adversarial review, fix, judge per API area (PROMPT.md 7.6)',
  whenToUse: 'For BACKLOG items of kind area. args: {milestone, shardDir, items: [{id, module, critical, reviewers}]} from tools/next-work.',
  phases: [
    { title: 'Spec and probes' },
    { title: 'Oracle' },
    { title: 'Implement' },
    { title: 'Review' },
    { title: 'Fix' },
    { title: 'Judge' },
  ],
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
}

const read = sections => `First read \`CLAUDE.md\`, then read the designated sections: ${sections}. Also read \`RULEBOOK.md\`.\n`
const where = `Work only inside the shard worktree ${args.shardDir} (cd there first). Commit your files by explicit path with messages starting "[${args.milestone}][<module>] ".\n`

const SPEC = {
  type: 'object',
  properties: {
    specMemo: { type: 'string' },
    publicProbes: { type: 'array', items: { type: 'string' } },
    holdoutProbeCount: { type: 'integer' },
    commits: { type: 'array', items: { type: 'string' } },
  },
  required: ['specMemo', 'publicProbes', 'holdoutProbeCount', 'commits'],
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
const IMPL = {
  type: 'object',
  properties: {
    commits: { type: 'array', items: { type: 'string' } },
    publicPass: { type: 'integer' },
    publicTotal: { type: 'integer' },
    notes: { type: 'string' },
  },
  required: ['commits', 'publicPass', 'publicTotal'],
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
  properties: {
    checkOk: { type: 'boolean' },
    publicPass: { type: 'integer' },
    publicTotal: { type: 'integer' },
    holdoutPass: { type: 'integer' },
    holdoutTotal: { type: 'integer' },
    fuzzerExists: { type: 'boolean' },
    fuzzDiffs: { type: 'integer' },
    detail: { type: 'string' },
  },
  required: ['checkOk', 'publicPass', 'publicTotal', 'holdoutPass', 'holdoutTotal', 'fuzzerExists', 'fuzzDiffs'],
}
const MERGE = {
  type: 'object',
  properties: { merged: { type: 'boolean' }, reason: { type: 'string' } },
  required: ['merged', 'reason'],
}

const rate = (pass, total) => (total > 0 ? (100 * pass) / total : 100)

const results = await pipeline(args.items, async item => {
  const area = item.id

  const spec = await agent(
    `${read('PROMPT.md §7.1 and §7.5–7.6')}${where}
Carry out steps 2–4 of PROMPT.md §7.6 for the API area ${area}: the spec memo in docs/spec/, the api-docs entries, the public declarations with nashiUnimplemented() bodies, the compile probes, and the probes (about 20% of them in conformance/holdout/). Do not read implementation bodies. Check that the declarations build with harness/build-request. Commit and report the commit hashes.`,
    { label: `spec ${area}`, phase: 'Spec and probes', schema: SPEC, ...ROLES.spec })
  if (!spec) return { area, status: 'failed', stage: 'spec' }

  const oracle = await agent(
    `${read('PROMPT.md §7.2')}${where}
Register every new probe of the area ${area} (public and holdout) with harness/oracle-request and wait until the goldens are available. Report how many goldens were produced, which probes were quarantined, and which were rejected (build error, crash, timeout) with the diagnostic for each. If the oracle cannot be reached, say so; the jobs stay queued.`,
    { label: `oracle ${area}`, phase: 'Oracle', schema: ORACLE, ...ROLES.helper })
  if (!oracle || !oracle.oracleReachable) return { area, status: 'waiting-for-oracle', stage: 'oracle' }
  if (oracle.rejected.length > 0) {
    await agent(
      `${read('PROMPT.md §7.1, §7.2, and §7.5–7.6')}${where}
The oracle rejected these probes of the area ${area}: ${JSON.stringify(oracle.rejected)}. A build error means the API name or type in the probe is wrong; a crash or timeout is an error in the probe. Fix each probe (and api-docs if a signature was wrong) or discard it, resubmit with harness/oracle-request until every remaining probe has a golden, and commit.`,
      { label: `probe-fix ${area}`, phase: 'Oracle', schema: SPEC, ...ROLES.spec })
  }

  const done = await agent(
    `${read('PROMPT.md §2.3 and §7.6')}${where}
Carry out step 6 of PROMPT.md §7.6 for the API area ${area}: implement until every public probe passes (make conform FILTER=${area}). The spec memo is ${spec.specMemo}. Do not read conformance/holdout/ or conformance/goldens/_holdout/. Commit and report the commit hashes and the public pass count.`,
    { label: `impl ${area}`, phase: 'Implement', schema: IMPL, ...(item.critical ? ROLES.implementerCritical : ROLES.implementer) })
  if (!done) return { area, status: 'failed', stage: 'implement' }

  const diff = `git -C ${args.shardDir} diff main...HEAD -- Sources/ (commits of this area: ${[...spec.commits, ...done.commits].join(' ')})`
  const reviewers = item.reviewers === 2 ? [1, 2] : [1]
  const reviews = (await parallel(reviewers.map(n => () =>
    agent(
      `${read('PROMPT.md §2.3 and §4.4')}
Review the change for the API area ${area}. Obtain the diff with: ${diff}. The spec memo is ${args.shardDir}/${spec.specMemo}. Read only the diff and the files it touches. Assume this change is wrong, and enumerate bugs and §2.3 violations. Do not fix anything.`,
      { label: `review${n} ${area}`, phase: 'Review', schema: FINDINGS, ...ROLES.reviewer })))).map(r => (r ? r.findings : null))
  if (reviews.some(r => r === null)) return { area, status: 'failed', stage: 'review' }

  let findings = reviews.flat()
  if (reviews.length === 2 && reviews[0].some(f => f.mustFix) !== reviews[1].some(f => f.mustFix)) {
    const ruling = await agent(
      `${read('PROMPT.md §2.3 and §4.4')}
Two reviewers disagree about the change for the API area ${area} (diff: ${diff}). Reviewer 1: ${JSON.stringify(reviews[0])}. Reviewer 2: ${JSON.stringify(reviews[1])}. Decide for each must-fix finding whether it is a real defect, and return the findings with mustFix set to your ruling.`,
      { label: `adjudicate ${area}`, phase: 'Review', schema: FINDINGS, ...ROLES.adjudicator })
    if (!ruling) return { area, status: 'failed', stage: 'adjudicate' }
    findings = ruling.findings
  }

  const verdict = await agent(
    `${read('PROMPT.md §2.3 and §7.4')}${where}
Apply the review findings for the API area ${area}: ${JSON.stringify(findings)}. Fix every must-fix finding, or say why it is not a defect. ${reviews.length === 2 ? `Reviewer 2 alone reported: ${JSON.stringify(reviews[1].filter(f => f.mustFix))}; count how many of those were real defects that reviewer 1 had not reported.` : 'Report 0 for secondReviewerNewDefects.'} Then run make conform HOLDOUT=1 FILTER=${area} and commit.`,
    { label: `fix ${area}`, phase: 'Fix', schema: VERDICT, ...(item.critical ? ROLES.fixerCritical : ROLES.fixer) })
  if (!verdict) return { area, status: 'failed', stage: 'fix' }

  const judged = await agent(
    `${read('PROMPT.md §7.3 and §7.4')}${where}
Judge the API area ${area}. Run, in this order, and report the numbers exactly: (1) make check; (2) make conform FILTER=${area}; (3) make conform HOLDOUT=1 FILTER=${area}; (4) if a fuzzer exists for the module ${item.module} under fuzz/, run 10,000 cases and report the number of diffs, otherwise report fuzzerExists false and fuzzDiffs 0. Do not edit anything.`,
    { label: `judge ${area}`, phase: 'Judge', schema: JUDGE, ...ROLES.helper })
  if (!judged) return { area, status: 'failed', stage: 'judge' }

  const publicRate = rate(judged.publicPass, judged.publicTotal)
  const holdoutRate = rate(judged.holdoutPass, judged.holdoutTotal)
  const base = { area, module: item.module, findings, judged, sampled: !!item.sampled, secondReviewerNewDefects: verdict.secondReviewerNewDefects }
  if (publicRate - holdoutRate > 10) return { ...base, status: 'sendback', reason: 'holdout pass rate is more than 10 points below public' }
  if (!judged.checkOk || judged.publicPass < judged.publicTotal || judged.holdoutPass < judged.holdoutTotal || judged.fuzzDiffs > 0) {
    return { ...base, status: 'failed', stage: 'judge' }
  }

  const merge = await agent(
    `${read('PROMPT.md §4.5')}
cd ${args.shardDir} and run harness/merge-request --json. Report whether it merged and the reason given.`,
    { label: `merge ${area}`, phase: 'Judge', schema: MERGE, ...ROLES.helper })
  return { ...base, status: merge && merge.merged ? 'merged' : 'merge-rejected', reason: merge ? merge.reason : 'no answer' }
})

return results.map((r, i) => r || { area: args.items[i].id, status: 'failed', stage: 'unknown' })
