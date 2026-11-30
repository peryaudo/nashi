export const meta = {
  name: 'rule-amend',
  description: 'Turn review findings that recurred five or more times into one-sentence RULEBOOK rules, reviewed by one reviewer',
  whenToUse: 'When harness/review-findings.jsonl holds a kind of finding five or more times. args: {milestone, shardDir, id, findingsLog}; id names this run, e.g. rule-amend-7. Result statuses: merged; sendback (judged and failed, counts as a failure, and reverted: when the result has reverted false, harness/item revert is not known to have succeeded, the commits of the unit may still be in the shard, and the item must not run again until what revertProblem says has been done there); lost (an agent gave no usable answer: not judged, the item stays queued, and a run lost after it committed is reverted: when the result has reverted false, the same holds as for a sendback, and the item must not run again until what revertProblem says has been done in the shard); no-change (no finding needed a rule: nothing was committed); refused (harness/merge-request refused the unit without judging it: its commits stay in the shard, it is not a failure and never recorded as merged, and running the workflow again does not clear it: follow harness/CYCLE.md step 7).',
  phases: [{ title: 'Amend' }, { title: 'Review' }, { title: 'Finalize' }, { title: 'Judge' }],
}

const FABLE = 'claude-fable-5-2'
const OPUS = 'claude-opus-5-5'
const ROLES = {
  ruleAmend: { model: FABLE, agentType: 'nashi-rule-amend' },
  reviewer: { model: FABLE, agentType: 'nashi-reviewer' },
  helperCritical: { model: OPUS, agentType: 'nashi-helper-critical' },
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
// What a helper relays of harness/merge-request --json: the command's own exit status, whether it
// printed a result at all, and the fields of that result.
const MERGE = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the number after "exit=" on the last line printed; -1 when there is no such line' },
    printedJson: { type: 'boolean', description: 'false when harness/merge-request printed no JSON object (it crashed, was killed, or rejected its arguments)' },
    merged: { type: 'boolean' },
    status: { type: 'string', enum: ['merged', 'sendback', 'lost'] },
    judged: { type: 'boolean' },
    reason: { type: 'string' },
    detail: { type: 'string' },
  },
  required: ['exitStatus', 'printedJson', 'merged', 'status', 'judged', 'reason'],
}
const mergeCommand = (unit, reviewerCount, area) => `harness/merge-request --item ${unit} --reviewers ${reviewerCount}${area ? ` --area ${area}` : ''} --json; echo "exit=$?"`
// A judge (harness/merge-request, tools/conform) can run past the 600 seconds an agent's foreground
// command gets (cycle 14: three units lost). longRun is the part of a helper's prompt that starts the
// command detached, waits for its exit in calls that each return, and then reads what it printed
// from files under .harness/, which git ignores. With unit it is a merge, which goes on and can merge
// after its helper is gone: step 1 then starts nothing when the run it finds merged the unit and the
// unit has no unmerged commit since, and that run is the one read (RULEBOOK R53).
function longRun(name, command, unit) {
  const dir = `${args.shardDir}/.harness/long/${name.replace(/[^A-Za-z0-9_.-]/g, '_')}`
  if (/['"$`\\\s]/.test(dir) || command.includes("'") || (unit !== undefined && !/^[A-Za-z0-9_.\/+-]+$/.test(unit))) {
    throw new Error(`the command or its directory cannot be quoted for a detached run: ${dir}: ${command}`)
  }
  const alive = `kill -0 "$(cat ${dir}/pid)" 2>/dev/null`
  const fresh = `mkdir -p ${dir} && : > ${dir}/pid && { setsid bash -c 'echo $$ > ${dir}/pid; ${command}' > ${dir}/out 2> ${dir}/err < /dev/null & } && timeout 10 bash -c 'until [ -s ${dir}/pid ]; do :; done' && echo "start=ok"`
  const merged = unit === undefined ? '' : `elif [ "$(tail -n 1 ${dir}/out 2>/dev/null)" = "exit=0" ]; then left="$(harness/item commits ${unit})" && if [ -n "$left" ]; then fresh; else echo "start=merged"; fi; `
  const start = `cd ${args.shardDir} && fresh() { ${fresh}; } && if [ -s ${dir}/pid ] && ${alive}; then echo "start=busy"; ${merged}else fresh; fi`
  const wait = `timeout 100 tail --pid="$(cat ${dir}/pid)" -f /dev/null; if ${alive}; then echo "state=running"; else echo "state=exited"; fi`
  const show = `cat ${dir}/out; cat ${dir}/err >&2`
  const found = unit === undefined ? '' : ' It prints "start=merged" when a run of this command that an earlier helper started has merged the unit and the unit has no unmerged commit since: nothing is started, that run is the command of this prompt, and steps 2 and 3 read it.'
  return `The command of this prompt is a judge that can take longer than the 600 seconds a foreground command gets, and a command cut off there has printed nothing you could relay. Never run it in the foreground. Wherever this prompt says to run it, do these three steps, each as one call, with the commands exactly as written.
Step 1, start it in the background:
${start}
It prints "start=ok", or "start=busy" when a run of this command that an earlier helper started is still going in this shard: repeat the command of step 2 until it prints "state=exited", then do step 1 again.${found} If step 1 prints none of these lines, answer as for a command that printed nothing.
Step 2, wait for its exit:
${wait}
Each call returns within 100 seconds. Repeat it for as long as it prints "state=running", however many calls that takes, and do not answer, start the command again, or stop it meanwhile.
Step 3, once step 2 has printed "state=exited", read what the command printed:
${show}
What step 3 prints is what the command printed, standard output and standard error apart, and it is what the rest of this prompt reads. The last line of its standard output is "exit=<status>" only when the command ran to its end; when that line is missing the command was killed, and you do not start it again.
`
}
const mergePrompt = (unit, command) => `${longRun(`merge-${unit}`, command, unit)}cd ${args.shardDir} and run: ${command}. Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line. If it printed a JSON object before that line, set printedJson to true and report merged, status, judged, reason, and detail exactly as that JSON printed them, changing and judging nothing. If it printed no JSON object, set printedJson to false, merged and judged to false, status to lost, and reason to what it printed instead. Do not edit anything and do not retry.`
// What harness/merge-request puts in front of every reason of a result no judge decided.
const NOT_JUDGED = 'not judged (lost): '
const refusal = merge => merge.status === 'lost' && merge.merged === false && merge.judged === false && typeof merge.reason === 'string' && merge.reason.startsWith(NOT_JUDGED)
// Only a printed result that agrees with itself and with the exit status of the command counts
// (harness/merge-request exits with 0 when it merged and with 1 when it did not). merged and
// sendback are the judges' verdicts; refused is merge-request's own refusal to judge; anything else
// is a failure of the machinery or a helper that relayed nothing usable, which is lost
// (PROMPT_AMENDMENTS item 17). Only what merge-request printed and exited with decides the outcome.
function outcomeOf(merge) {
  if (!merge || merge.printedJson !== true) return 'lost'
  if (merge.status === 'merged' && merge.merged === true && merge.judged === true && merge.exitStatus === 0) return 'merged'
  if (merge.status === 'sendback' && merge.merged === false && merge.judged === true && merge.exitStatus === 1) return 'sendback'
  if (refusal(merge) && merge.exitStatus === 1) return 'refused'
  return 'lost'
}
// The reason of a unit that is refused or lost at the merge stage. A lost one may still have been
// decided by the merge queue, which the reason says how to find out before the unit runs again.
function unmerged(merge) {
  const decided = '; the last line of harness/state/merge-log.jsonl for this item, if this run wrote one, holds what the merge queue decided'
  if (!merge) return { reason: `the merge helper gave no answer${decided}` }
  const exit = `exit status ${JSON.stringify(merge.exitStatus)}`
  let reason = merge.reason
  if (merge.printedJson !== true) reason = `harness/merge-request printed no result (${exit}): ${merge.reason}${decided}`
  else if (outcomeOf(merge) !== 'refused') reason = `the merge helper's report contradicts itself (merged ${merge.merged}, status ${merge.status}, judged ${merge.judged}, ${exit}): ${merge.reason}${decided}`
  return merge.detail ? { reason, detail: merge.detail } : { reason }
}
// What a helper relays of harness/item revert: the command's own exit status and what it printed.
const REVERT = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the number after "exit=" on the last line printed; -1 when there is no such line' },
    detail: { type: 'string' },
  },
  required: ['exitStatus'],
}
const revertPrompt = unit => `cd ${args.shardDir} and run: harness/item revert ${unit}; echo "exit=$?". Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line, and put everything else it printed in detail. Do not use any other git command, do not edit anything, and do not retry.`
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
const revert = async () => revertOutcome(unit, await agent(
  `${preface}${revertPrompt(unit)}`,
  { label: 'revert rules', phase: 'Judge', schema: REVERT, ...ROLES.helperCritical }))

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
const mergeText = `${preface}${mergePrompt(unit, mergeCommand(unit, 1, null))}`
// A merge helper that gave no answer may have left harness/merge-request going, so a second one is
// asked once: its step 1 waits for that run, reads it if it merged, and starts the command otherwise.
const merge = (await agent(mergeText, { label: 'merge rules', phase: 'Judge', schema: MERGE, ...ROLES.helperCritical }))
  || (await agent(mergeText, { label: 'merge-again rules', phase: 'Judge', schema: MERGE, ...ROLES.helperCritical }))
const outcome = outcomeOf(merge)
if (outcome === 'sendback') {
  const undone = await revert()
  return { id: unit, status: 'sendback', reason: merge.reason, detail: merge.detail, ...undone }
}
// The rules are still committed in the shard when the unit was refused or the helper was lost, so the
// result keeps what a later merge of them would need.
const kept = { rules: final.rules, regenerate: final.regenerate, promotedToClaudeMd: final.promotedToClaudeMd }
if (outcome === 'refused') return { id: unit, status: 'refused', stage: 'merge', reviewers: 1, ...unmerged(merge), ...kept }
if (outcome !== 'merged') return { id: unit, status: 'lost', stage: 'merge', ...unmerged(merge), ...kept }
return { id: unit, status: 'merged', ...kept }
