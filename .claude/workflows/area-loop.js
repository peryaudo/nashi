export const meta = {
  name: 'area-loop',
  description: 'Spec, probes, oracle, implement, adversarial review, fix, judge per API area (PROMPT.md 7.6)',
  whenToUse: 'For BACKLOG items of kind area. args: {milestone, shardDir, items: [{id, module, critical, reviewers, sampled}]} from tools/next-work. Result statuses: merged, sendback (judged and failed), lost (not judged; the item stays queued), nothing-to-merge (no unmerged commits carry the tag of the unit: record it as merged if git log main shows the unit, otherwise it was never committed).',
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
// All commits of one unit carry its tag; review, merge, and revert select commits by it.
const where = unit => `Work only inside the shard worktree ${args.shardDir} (cd there first). Commit your files by explicit path; every commit subject must start with "[${args.milestone}][<module>] " and end with " (item: ${unit})".\n`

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
// The fields harness/merge-request --json prints, relayed by a helper, plus nothingToMerge.
const MERGE = {
  type: 'object',
  properties: {
    merged: { type: 'boolean' },
    status: { type: 'string', enum: ['merged', 'sendback', 'lost'] },
    judged: { type: 'boolean' },
    reason: { type: 'string' },
    detail: { type: 'string' },
    nothingToMerge: { type: 'boolean', description: 'true only when the reason says that no commits tagged for the item lie between main and the shard HEAD' },
  },
  required: ['merged', 'status', 'judged', 'reason', 'nothingToMerge'],
}
// Only a report that agrees with itself counts as merged or as a judged failure; anything else was
// not decided by a judge and is lost (PROMPT_AMENDMENTS item 17).
function outcomeOf(merge) {
  if (!merge) return 'lost'
  if (merge.status === 'merged' && merge.merged === true && merge.judged === true) return 'merged'
  if (merge.status === 'sendback' && merge.merged === false && merge.judged === true) return 'sendback'
  if (merge.status === 'lost' && merge.merged === false && merge.judged === false && merge.nothingToMerge === true) return 'nothing-to-merge'
  return 'lost'
}
function unmerged(merge) {
  if (!merge) return { reason: 'the merge helper gave no answer' }
  const agrees = merge.status === 'lost' && merge.merged === false && merge.judged === false
  const said = { reason: agrees ? merge.reason : `the merge helper's report contradicts itself (merged ${merge.merged}, status ${merge.status}, judged ${merge.judged}): ${merge.reason}` }
  return merge.detail ? { ...said, detail: merge.detail } : said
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
cd ${args.shardDir} and run: harness/merge-request --item ${unit} --reviewers ${reviewerCount}${area ? ` --area ${area}` : ''} --json. Report merged, status, judged, reason, and detail exactly as its JSON printed them. Set nothingToMerge to true only if the reason says that no commits tagged for the item lie between main and the shard HEAD, and to false otherwise. Do not edit anything and do not retry.`,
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
// agent died or hit a limit, or the merge queue refused the unit unjudged: its commits stay in the
// shard and the item goes back on the queue without counting as a failure) | nothing-to-merge (the
// unit has no unmerged commits, so queueing it again cannot merge it) | waiting-for-oracle.
async function finish(unit, base, critical, reviewerCount, area) {
  const merge = await mergeUnit(unit, critical, reviewerCount, area)
  const outcome = outcomeOf(merge)
  if (outcome === 'merged') return { ...base, status: 'merged' }
  if (outcome === 'sendback') {
    await revertUnit(unit, critical)
    return { ...base, status: 'sendback', reason: merge.reason, detail: merge.detail }
  }
  return { ...base, status: outcome, stage: 'merge', ...unmerged(merge) }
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

const results = await pipeline(args.items, async item => {
  const area = item.id
  const base = { id: area, module: item.module, reviewers: item.reviewers }
  const lost = stage => ({ ...base, status: 'lost', stage })

  const spec = await agent(
    `${read('PROMPT.md §7.1 and §7.5–7.6')}${where(area)}
Carry out steps 2–4 of PROMPT.md §7.6 for the API area ${area}: the spec memo in docs/spec/, the api-docs entries, the public declarations with nashiUnimplemented("<Type.member>") bodies, the compile probes, and the probes (about 20% of them in conformance/holdout/, at least one). Do not read implementation bodies. Check that the declarations build with harness/build-request. Commit.`,
    { label: `spec ${area}`, phase: 'Spec and probes', schema: SPEC, ...ROLES.spec })
  if (!spec) return lost('spec')
  if (spec.publicProbeCount < 1 || spec.holdoutProbeCount < 1) {
    await revertUnit(area, item.critical)
    return { ...base, status: 'sendback', reason: 'the area has no public probes or no holdout probes' }
  }

  let oracle = await agent(
    `${read('PROMPT.md §7.2')}${where(area)}
Register every new probe of the area ${area} (public and holdout) with harness/oracle-request and wait until the goldens are available. Commit the goldens the oracle daemon wrote, without changing them. Report how many goldens were produced, which probes were quarantined, and which were rejected (build error, crash, timeout) with the diagnostic for each. If the oracle cannot be reached, say so; the jobs stay queued.`,
    { label: `oracle ${area}`, phase: 'Oracle', schema: ORACLE, ...helperFor(item.critical) })
  if (!oracle) return lost('oracle')
  if (!oracle.oracleReachable) return { ...base, status: 'waiting-for-oracle' }
  if (oracle.rejected.length > 0) {
    oracle = await agent(
      `${read('PROMPT.md §7.1, §7.2, and §7.5–7.6')}${where(area)}
The oracle rejected these probes of the area ${area}: ${JSON.stringify(oracle.rejected)}. A build error means the API name or type in the probe is wrong; a crash or timeout is an error in the probe. Fix each probe (and api-docs if a signature was wrong) or discard it, resubmit with harness/oracle-request until every remaining probe has a golden or is quarantined, and commit. Report the final counts; list under rejected only probes you could not repair and therefore deleted.`,
      { label: `probe-fix ${area}`, phase: 'Oracle', schema: ORACLE, ...ROLES.spec })
    if (!oracle) return lost('probe-fix')
    if (!oracle.oracleReachable) return { ...base, status: 'waiting-for-oracle' }
  }

  const done = await agent(
    `${read('PROMPT.md §2.3 and §7.6')}${where(area)}
Carry out step 6 of PROMPT.md §7.6 for the API area ${area}: implement until every public probe passes (make conform FILTER=${area}). The spec memo is ${spec.specMemo}. Do not read conformance/holdout/ or conformance/goldens/_holdout/, and do not change probes or goldens. Commit.`,
    { label: `impl ${area}`, phase: 'Implement', schema: WORK, ...implementerFor(item.critical) })
  if (!done) return lost('implement')

  const reviewed = await reviewAndFix(area, `the API area ${area} (spec memo ${spec.specMemo})`, item.critical, item.reviewers,
    `make conform HOLDOUT=1 FILTER=${area}, and if a fuzzer for the module ${item.module} exists under fuzz/, 10,000 fuzz cases`)
  if (!reviewed) return lost('review')

  return finish(area, { ...base, findings: reviewed.findings, secondReviewerNewDefects: reviewed.verdict.secondReviewerNewDefects }, item.critical, item.reviewers, area)
})

return results.map((r, i) => r || { id: args.items[i].id, status: 'lost', stage: 'unknown' })
