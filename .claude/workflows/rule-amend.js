export const meta = {
  name: 'rule-amend',
  description: 'Turn review findings that recurred five or more times into one-sentence RULEBOOK rules, reviewed by two reviewers',
  whenToUse: 'When harness/review-findings.jsonl holds a kind of finding five or more times. args: {milestone, shardDir, id, findingsLog}; id names this run, e.g. rule-amend-7. Result statuses: merged, sendback (judged and failed), lost (not judged; the item stays queued), nothing-to-merge (no unmerged commits carry the tag of the unit: record it as merged if git log main shows the unit, otherwise it was never committed).',
  phases: [{ title: 'Amend' }, { title: 'Review' }, { title: 'Finalize' }, { title: 'Judge' }],
}

const FABLE = 'claude-fable-5-2'
const ROLES = {
  ruleAmend: { model: FABLE, agentType: 'nashi-rule-amend' },
  reviewer: { model: FABLE, agentType: 'nashi-reviewer' },
  helperCritical: { model: FABLE, agentType: 'nashi-helper-critical' },
}
const AMEND = {
  type: 'object',
  properties: {
    rules: { type: 'array', items: { type: 'object', properties: { rule: { type: 'string' }, kind: { type: 'string' }, occurrences: { type: 'integer' } }, required: ['rule', 'kind', 'occurrences'] } },
    regenerate: { type: 'array', items: { type: 'string' }, description: 'BACKLOG ids of the deliverables to regenerate under the new rules' },
    promotedToClaudeMd: { type: 'array', items: { type: 'string' } },
    committed: { type: 'boolean' },
  },
  required: ['rules', 'regenerate', 'promotedToClaudeMd', 'committed'],
}
const FINDINGS = {
  type: 'object',
  properties: {
    findings: { type: 'array', items: { type: 'object', properties: { mustFix: { type: 'boolean' }, problem: { type: 'string' } }, required: ['mustFix', 'problem'] } },
  },
  required: ['findings'],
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
const DONE = { type: 'object', properties: { ok: { type: 'boolean' } }, required: ['ok'] }
const unit = args.id
const preface = `First read \`CLAUDE.md\`, then read the designated sections: PROMPT.md §2, §4.4 and §8.3. Also read \`PROMPT_AMENDMENTS.md\` and \`RULEBOOK.md\`.\n`
const where = `Work only inside the shard worktree ${args.shardDir} (cd there first). Commit RULEBOOK.md (and CLAUDE.md if changed) by explicit path; the commit subject must start with "[${args.milestone}][process] " and end with " (item: ${unit})".\n`
const revert = () => agent(
  `${preface}cd ${args.shardDir} and run: harness/item revert ${unit}. Report whether it succeeded. Do not use any other git command.`,
  { label: 'revert rules', phase: 'Judge', schema: DONE, ...ROLES.helperCritical })

phase('Amend')
const amended = await agent(
  `${preface}${where}
Read the review findings log ${args.findingsLog}. For every kind of finding that has appeared five or more times and that no existing rule covers, add exactly one one-sentence rule to RULEBOOK.md, and list the BACKLOG ids of the deliverables that should be regenerated under the new rule. Promote a rule to CLAUDE.md only if it applies to every role and is critical; CLAUDE.md must stay within 100 lines and its constraint lines must not change. If there is nothing to add, change nothing and report no rules. Otherwise commit.`,
  { label: 'amend rules', phase: 'Amend', schema: AMEND, ...ROLES.ruleAmend })
if (!amended) return { id: unit, status: 'lost', stage: 'amend' }
if (amended.rules.length === 0) return { id: unit, status: 'no-change', rules: [] }

phase('Review')
// RULEBOOK.md and CLAUDE.md are critical paths: both reviews are required, and a must-fix finding of either stands.
const reviews = await parallel([1, 2].map(n => () =>
  agent(
    `${preface}
Review the change to RULEBOOK.md and CLAUDE.md, obtained with: cd ${args.shardDir} && harness/item diff ${unit}. Assume it is wrong: look for a rule that contradicts or loosens PROMPT.md §2, a rule longer than one sentence, a rule that duplicates an existing one, and any change to the constraint lines of CLAUDE.md. Do not fix anything.`,
    { label: `review${n} rules`, phase: 'Review', schema: FINDINGS, ...ROLES.reviewer })))
if (reviews.length !== 2 || reviews.some(r => !r)) {
  await revert()
  return { id: unit, status: 'lost', stage: 'review' }
}
const mustFix = reviews.flatMap(r => r.findings).filter(f => f.mustFix)

phase('Finalize')
let final = amended
if (mustFix.length > 0) {
  final = await agent(
    `${preface}${where}
Reviewers found these problems in your committed change to RULEBOOK.md and CLAUDE.md (item ${unit}): ${JSON.stringify(mustFix)}. Fix every one, withdrawing a rule that cannot be fixed. Run make check; it must pass. Commit, and report the final rules and the deliverables to regenerate.`,
    { label: 'finalize rules', phase: 'Finalize', schema: AMEND, ...ROLES.ruleAmend })
  if (!final) {
    await revert()
    return { id: unit, status: 'lost', stage: 'finalize' }
  }
}

phase('Judge')
const merge = await agent(
  `${preface}cd ${args.shardDir} and run: harness/merge-request --item ${unit} --reviewers 2 --json. Report merged, status, judged, reason, and detail exactly as its JSON printed them. Set nothingToMerge to true only if the reason says that no commits tagged for the item lie between main and the shard HEAD, and to false otherwise. Do not edit anything and do not retry.`,
  { label: 'merge rules', phase: 'Judge', schema: MERGE, ...ROLES.helperCritical })
const outcome = outcomeOf(merge)
if (outcome === 'sendback') {
  await revert()
  return { id: unit, status: 'sendback', reason: merge.reason, detail: merge.detail }
}
if (outcome !== 'merged') return { id: unit, status: outcome, stage: 'merge', ...unmerged(merge) }
return { id: unit, status: 'merged', rules: final.rules, regenerate: final.regenerate, promotedToClaudeMd: final.promotedToClaudeMd }
