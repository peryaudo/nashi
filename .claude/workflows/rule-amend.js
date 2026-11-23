export const meta = {
  name: 'rule-amend',
  description: 'Turn review findings that recurred five or more times into one-sentence RULEBOOK rules, reviewed by two reviewers',
  whenToUse: 'When harness/review-findings.jsonl holds a kind of finding five or more times. args: {milestone, findingsLog}. Runs in the root worktree.',
  phases: [{ title: 'Amend' }, { title: 'Review' }, { title: 'Finalize' }],
}

const FABLE = 'claude-fable-5-2'
const ROLES = {
  ruleAmend: { model: FABLE, agentType: 'nashi-rule-amend' },
  reviewer: { model: FABLE, agentType: 'nashi-reviewer' },
}
const AMEND = {
  type: 'object',
  properties: {
    rules: { type: 'array', items: { type: 'object', properties: { rule: { type: 'string' }, kind: { type: 'string' }, occurrences: { type: 'integer' } }, required: ['rule', 'kind', 'occurrences'] } },
    regenerate: { type: 'array', items: { type: 'string' }, description: 'deliverables (area ids or paths) to mark for regeneration' },
    promotedToClaudeMd: { type: 'array', items: { type: 'string' } },
  },
  required: ['rules', 'regenerate', 'promotedToClaudeMd'],
}
const FINDINGS = {
  type: 'object',
  properties: {
    findings: { type: 'array', items: { type: 'object', properties: { mustFix: { type: 'boolean' }, problem: { type: 'string' } }, required: ['mustFix', 'problem'] } },
  },
  required: ['findings'],
}

phase('Amend')
const amended = await agent(
  `First read \`CLAUDE.md\`, then read the designated sections: PROMPT.md §4.4 and §8.3. Also read \`RULEBOOK.md\`.
Read the review findings log ${args.findingsLog}. For every kind of finding that has appeared five or more times and that no existing rule covers, add exactly one one-sentence rule to RULEBOOK.md, and list the deliverables that should be regenerated under the new rule. Promote a rule to CLAUDE.md only if it applies to every role and is critical; CLAUDE.md must stay within 100 lines and its constraint lines must not change. Do not commit yet.`,
  { label: 'amend rules', phase: 'Amend', schema: AMEND, ...ROLES.ruleAmend })
if (!amended) return { status: 'failed', stage: 'amend' }
if (amended.rules.length === 0) return { status: 'no-change', rules: [] }

phase('Review')
const reviews = (await parallel([1, 2].map(n => () =>
  agent(
    `First read \`CLAUDE.md\`, then read the designated sections: PROMPT.md §2 and §8.3.
Review the uncommitted change to RULEBOOK.md and CLAUDE.md (git diff -- RULEBOOK.md CLAUDE.md). Assume it is wrong: look for a rule that contradicts or loosens PROMPT.md §2, a rule longer than one sentence, a rule that duplicates an existing one, and any change to the constraint lines of CLAUDE.md. Do not fix anything.`,
    { label: `review${n} rules`, phase: 'Review', schema: FINDINGS, ...ROLES.reviewer })))).filter(Boolean)
const mustFix = reviews.flatMap(r => r.findings).filter(f => f.mustFix)

phase('Finalize')
const final = await agent(
  `First read \`CLAUDE.md\`, then read the designated sections: PROMPT.md §4.4 and §8.3. Also read \`RULEBOOK.md\`.
Reviewers found these problems in your uncommitted change to RULEBOOK.md and CLAUDE.md: ${JSON.stringify(mustFix)}. Fix them (withdraw a rule if it cannot be fixed). Run make check; it must pass. Commit RULEBOOK.md (and CLAUDE.md if changed) by explicit path with a message starting "[${args.milestone}][process] ". Report the final rules.`,
  { label: 'finalize rules', phase: 'Finalize', schema: AMEND, ...ROLES.ruleAmend })
return { status: final ? 'amended' : 'failed', reviewers: reviews.length, ...(final || amended) }
