export const meta = {
  name: 'area-loop',
  description: 'Spec, probes, oracle, implement, adversarial review, fix, judge per API area (PROMPT.md 7.6)',
  whenToUse: 'For BACKLOG items of kind area. args: {milestone, shardDir, items: [{id, module, critical, reviewers, sampled}]} from tools/next-work. A result that reached the fixer carries outOfScope: the must-fix findings whose file lies outside the unit, reported and left unfixed (queue each as its own item). Result statuses: merged; sendback (judged and failed: reverted, counts as a failure); lost (an agent gave no usable answer, or the implementer left no commit for the reviewers to read: not judged, the item stays queued); waiting-for-oracle (the oracle cannot be reached: the item stays queued); refused (harness/merge-request refused the unit without judging it: its commits stay in the shard, it is not a failure and never recorded as merged, and running the workflow again does not clear it: follow harness/CYCLE.md step 7).',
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
