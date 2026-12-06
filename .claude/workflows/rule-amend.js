export const meta = {
  name: 'rule-amend',
  description: 'Turn review findings that recurred five or more times into one-sentence RULEBOOK rules, reviewed by one reviewer',
  whenToUse: 'When harness/review-findings.jsonl holds a kind of finding five or more times. args: {milestone, shardDir, id, findingsLog}; id names this run, e.g. rule-amend-7. Result statuses: queued (the unit passed review and is a request of harness/merge-daemon, named by requestId: nothing is recorded until the result of the daemon, harness/state/merge-results/<requestId>.json, is there, whose status is merged, sendback, refused, or lost as described here, with reverted and revertProblem in a sendback, which the daemon reverted, and which is recorded as harness/CYCLE.md step 7 says); merged; sendback (judged and failed, counts as a failure, and reverted: when the result has reverted false, harness/item revert is not known to have succeeded, the commits of the unit may still be in the shard, and the item must not run again until what revertProblem says has been done there); lost (an agent gave no usable answer: not judged, the item stays queued, and a run lost after it committed is reverted: when the result has reverted false, the same holds as for a sendback, and the item must not run again until what revertProblem says has been done in the shard); no-change (no finding needed a rule: nothing was committed); refused (harness/merge-request refused the unit without judging it: its commits stay in the shard, it is not a failure and never recorded as merged, and running the workflow again does not clear it: follow harness/CYCLE.md step 7).',
  phases: [{ title: 'Amend' }, { title: 'Review' }, { title: 'Finalize' }, { title: 'Judge' }],
}

const FABLE = 'claude-fable-5-2'
const OPUS = 'claude-opus-5-5'
const SONNET = 'claude-sonnet-5-5'
const ROLES = {
  ruleAmend: { model: OPUS, agentType: 'nashi-rule-amend' },
  reviewer: { model: FABLE, agentType: 'nashi-reviewer' },
  helperCritical: { model: SONNET, agentType: 'nashi-helper-critical' },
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
// A helper runs the one command it is given and returns the JSON line it printed unchanged
// (PROMPT_AMENDMENTS item 37 (b), (c)): harness/step decides what the output of a command means, and
// the workflow branches on the parsed line. A step that runs long prints "pending" with the name of
// its run, and another helper is given `harness/step wait <run>`, at most STEP_ROUNDS times.
const STEP_ROUNDS = 500
const STEP_RUN = /^[A-Za-z0-9_.-]+$/
const stepPrompt = command => `Run this one command with the Bash tool and a timeout of 600000 ms, and nothing else: cd ${args.shardDir} && harness/step ${command}
Return the one JSON line it prints as your answer, unchanged.`
async function step(command, options) {
  const ask = (text, label) => agent(stepPrompt(text), { label, phase: options.phase, schema: options.schema, effort: 'low', ...ROLES.helperCritical })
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
async function queueUnit(unit) {
  const command = `queue-merge --item ${unit} --reviewers 1`
  return (await step(command, { label: 'merge rules', phase: 'Judge', schema: QUEUED }))
    || (await step(command, { label: 'merge-again rules', phase: 'Judge', schema: QUEUED }))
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
const unit = args.id
const preface = `First read \`CLAUDE.md\`, then read the designated sections: PROMPT.md §2, §4.4 and §8.3. Also read \`PROMPT_AMENDMENTS.md\` and \`RULEBOOK.md\`.\n`
const where = `Work only inside the shard worktree ${args.shardDir} (cd there first). Commit RULEBOOK.md (and CLAUDE.md if changed) by explicit path. Write every commit message in the form of harness/commit-template.txt: a subject "[${args.milestone}][process] <summary>" of at most 72 characters, a blank line, a description of what changed and why wrapped at 72 columns, a blank line, and the trailer "Item: ${unit}"; pass it with \`git commit -F - -- <paths> <<'EOF'\`. The commit-msg hook rejects anything else.\n`
// What revertOutcome says of the revert, for the result of the unit.
const revert = async () => revertOutcome(unit, await step(`revert ${unit}`, { label: 'revert rules', phase: 'Judge', schema: REVERT }))

phase('Amend')
const amended = await agent(
  `${preface}${where}
Read the review findings log ${args.findingsLog}. For every kind of finding that has appeared five or more times and that no existing rule covers, add exactly one one-sentence rule to RULEBOOK.md, and list the BACKLOG ids of the deliverables that should be regenerated under the new rule. Promote a rule to CLAUDE.md only if it applies to every role and is critical; CLAUDE.md must stay within 100 lines and its constraint lines must not change. If there is nothing to add, change nothing and report no rules. Otherwise commit.`,
  { label: 'amend rules', phase: 'Amend', schema: AMEND, ...ROLES.ruleAmend })
if (!amended) return { id: unit, status: 'lost', stage: 'amend' }
if (amended.rules.length === 0) return { id: unit, status: 'no-change', rules: [] }

phase('Review')
// RULEBOOK.md and CLAUDE.md are critical paths: both reviews are required, and a must-fix finding of either stands.
const reviews = await parallel([1].map(n => () =>
  agent(
    `${preface}
Review the change to RULEBOOK.md and CLAUDE.md, obtained with: cd ${args.shardDir} && harness/item diff ${unit}. Assume it is wrong: look for a rule that contradicts or loosens PROMPT.md §2, a rule longer than one sentence, a rule that duplicates an existing one, and any change to the constraint lines of CLAUDE.md. Do not fix anything.`,
    { label: `review${n} rules`, phase: 'Review', schema: FINDINGS, ...ROLES.reviewer })))
if (reviews.length !== 1 || reviews.some(r => !r)) {
  const undone = await revert()
  return { id: unit, status: 'lost', stage: 'review', ...undone }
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
    const undone = await revert()
    return { id: unit, status: 'lost', stage: 'finalize', ...undone }
  }
}

phase('Judge')
// The rules stay committed in the shard until the merge daemon has judged them, so the result keeps
// what the record of the merge needs.
const kept = { rules: final.rules, regenerate: final.regenerate, promotedToClaudeMd: final.promotedToClaudeMd }
return queuedOutcome(await queueUnit(unit), { id: unit, reviewers: 1, ...kept })
