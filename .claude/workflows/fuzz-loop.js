export const meta = {
  name: 'fuzz-loop',
  description: 'Differential fuzzing: run, minimize diffs, group by root cause and area, the burndown fix loop, the run of the regression cases, then their merge',
  whenToUse: 'For BACKLOG items of kind fuzz. args: {milestone, shardDir, id, module, seedStart, seedEnd, critical, reviewers}. The fixes run as burndown units <id>-<slug>, each judged by the gate of the <Module>/<Area> its cases belong to, and their results are in groups, to be recorded one by one as results of burndown. The status is that of the unit <id>, the regression cases of conformance/regressions/<Module>/, which is submitted only once every group has merged and tools/conform, run in the shard after those merges, has printed that every regression case of the module passes. Every result that read the run carries cases, diffs, simulatorCrashes (the ids of the cases that ended the simulator host, s<seed> being the case the generator makes of that seed: queue a generator-exclusion task for them), unstable, and runOutput (the file in the shard that holds what the run printed, with those cases in full). Result statuses: clean (no case differs and the shard holds no unmerged commit of the unit); merged (the regression cases are on main, after every group); groups-unmerged (at least one group did not merge, so the unit was not submitted and its commits stay in the shard: bring each group to main as its own burndown result says); cases-differ (every group merged and the cases listed in failing still differ in the shard, as tools/conform printed: a fix did not change what its case shows, so it counts as a failure of the item, the unit was not submitted, its commits stay in the shard, and the next run of the id finds the cases again and fixes again); cases-unmerged (no case differs in the shard, and the commits listed in commits, regression cases an earlier run of the id committed, are not on main: the run was made on the shard, whose tree holds the fixes of groups that have not merged, so it does not show that main holds them, nothing was submitted, and running the workflow again does not clear it: when the merge log shows every group of the earlier results merged, submit the unit in the shard with harness/merge-request --item <id> --reviewers 1, as harness/CYCLE.md step 7 does for a refused unit); sendback (the unit was judged and failed, counts as a failure, and reverted: when the result has reverted false, harness/item revert is not known to have succeeded, the commits of the unit may still be in the shard, and the item must not run again until what revertProblem says has been done there); lost (an agent gave no usable answer, or what it relayed contradicts itself, or regression cases are uncommitted, or tools/conform gave no verdict on the regression cases: not judged, the item stays queued); refused (harness/merge-request refused the unit without judging it: its commits stay in the shard, it is not a failure and never recorded as merged, and running the workflow again does not clear it: follow harness/CYCLE.md step 7); waiting-for-oracle (the run or the minimizer exited with status 6: the batch stays queued and the item goes back on the queue uncounted); fuzz-failed (the run or the minimizer, named by stage, exited with a status that is no verdict, given as exitStatus with what it printed in detail: not a failure of the item, and it is not launched again until the cause is gone); not-reproduced (cases differed in the run and none differed when the minimizer ran them again, listed in notDiffering: nothing was written and nothing is fixed).',
  phases: [{ title: 'Fuzz' }, { title: 'Minimize' }, { title: 'Group' }, { title: 'Implement' }, { title: 'Review' }, { title: 'Fix' }, { title: 'Judge' }],
}

const FABLE = 'claude-fable-5-2'
const OPUS = 'claude-opus-5-5'
const ROLES = {
  helper: { model: OPUS, agentType: 'nashi-helper' },
  helperCritical: { model: OPUS, agentType: 'nashi-helper-critical' },
  spec: { model: FABLE, agentType: 'nashi-spec-author' },
}
// Every role but review, adjudication, and the spec author runs on Opus, critical path or not; the
// -critical roles stay roles of their own so that the record tells the two kinds of unit apart
// (PROMPT_AMENDMENTS items 34 and 36).
const helperFor = critical => (critical ? ROLES.helperCritical : ROLES.helper)
// No unit has more than one reviewer (PROMPT_AMENDMENTS item 23).
const REVIEWERS = 1

const read = sections => `First read \`CLAUDE.md\`, then read the designated sections: ${sections}. Also read \`PROMPT_AMENDMENTS.md\` and \`RULEBOOK.md\`.\n`

// The arguments become parts of shell commands and of paths.
const MODULE = /^[A-Za-z][A-Za-z0-9_]*$/
const seed = value => Number.isInteger(value) && value >= 0 && value <= Number.MAX_SAFE_INTEGER
if (typeof args.id !== 'string' || !/^[A-Za-z0-9_.\/+-]+$/.test(args.id) || typeof args.module !== 'string' || !MODULE.test(args.module)
  || !seed(args.seedStart) || !seed(args.seedEnd) || args.seedStart > args.seedEnd
  || typeof args.shardDir !== 'string' || /['"$`\\\s]/.test(args.shardDir)) {
  throw new Error(`fuzz-loop cannot use its arguments: ${JSON.stringify({ id: args.id, module: args.module, seedStart: args.seedStart, seedEnd: args.seedEnd, shardDir: args.shardDir })}`)
}
// The names of the two runs for harness/long-run, the work directory both use, and the file that
// keeps what the fuzz run printed (fuzz/minimize/README.md, "Commands").
const slugOfId = args.id.replace(/[^A-Za-z0-9_.-]/g, '_')
const RUN_NAME = `fuzz-${slugOfId}`
const MINIMIZE_NAME = `minimize-${slugOfId}`
const WORK = `.build/fuzz/${args.module}/seeds-${args.seedStart}-${args.seedEnd}`
const RUN_OUTPUT = `${args.shardDir}/.harness/long-run/${RUN_NAME}/out`
const REGRESSIONS = `conformance/regressions/${args.module}`

// What a helper relays of fuzz/<Module>/run: the command's own exit status and the fields of the
// summary it printed.
const RUN = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the number after "exit=" that harness/long-run wait printed below "state=exited"; -1 when it printed "exit=killed" or no such line' },
    printedSummary: { type: 'boolean', description: 'false when the run did not end by printing a JSON object that has the member "cases"' },
    cases: { type: 'integer' },
    diffs: { type: 'integer' },
    diffFiles: { type: 'array', items: { type: 'string' }, description: 'the strings of "diff_files", exactly as printed, in order' },
    simulatorCrashes: { type: 'array', items: { type: 'string' }, description: 'the "id" of every entry of "simulator_crashes", in order' },
    unstable: { type: 'array', items: { type: 'string' }, description: 'the "id" of every entry of "unstable", in order' },
    detail: { type: 'string' },
  },
  required: ['exitStatus', 'printedSummary', 'cases', 'diffs', 'diffFiles', 'simulatorCrashes', 'unstable'],
}
// What a helper relays of fuzz/minimize/minimize and of the commit of what it wrote.
const MINIMIZED = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the number after "exit=" that harness/long-run wait printed below "state=exited"; -1 when it printed "exit=killed" or no such line' },
    printedResult: { type: 'boolean', description: 'false when the minimizer did not end by printing a JSON object that has the member "regressions"' },
    regressionCases: { type: 'array', items: { type: 'string' }, description: 'the strings of "regressions", exactly as printed, in order' },
    notDiffering: { type: 'array', items: { type: 'string' }, description: 'the strings of "not_differing", exactly as printed, in order' },
    committed: { type: 'boolean', description: 'true only when step 4 made a commit' },
    uncommitted: { type: 'integer', description: 'the number of lines step 5 printed before its last line "exit=0"; -1 when its last line is anything else or the step was not reached' },
    detail: { type: 'string' },
  },
  required: ['exitStatus', 'printedResult', 'regressionCases', 'notDiffering', 'committed', 'uncommitted'],
}
const GROUPS = {
  type: 'object',
  properties: {
    groups: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          slug: { type: 'string', description: 'lower-case letters, digits, and single hyphens between them' },
          area: { type: 'string', description: '<Module>/<Area>: the area whose gate judges the fix' },
          hint: { type: 'string' },
          cases: { type: 'array', items: { type: 'string' }, description: 'the regression case files of the group, each exactly as given' },
        },
        required: ['slug', 'area', 'hint', 'cases'],
      },
    },
  },
  required: ['groups'],
}

// The three calls that run a command through harness/long-run, which returns from each within four
// minutes while the command goes on. A run of the name that an earlier helper left is waited for
// and then started again: the fuzz run and the minimizer keep what they have judged and go on from
// there (RULEBOOK R53).
function detached(name, command) {
  const at = `cd ${args.shardDir} && harness/long-run`
  return `The command takes long, up to hours. Never run it in the foreground and never start it any other way. Do these calls, each as one call, with the commands exactly as written.
Call 1, start it:
${at} start ${name} ${command}
It prints "start=ok". When it prints "start=busy", a run that an earlier helper started is still going: do call 2 until that run has exited, then do call 1 again, which goes on from what that run has judged.
Call 2, wait for its exit:
${at} wait ${name}
Each call returns within four minutes. Repeat it for as long as it prints "state=running", however many calls that takes, and do not answer, start the command again, or stop it meanwhile. Once it prints "state=exited", the next line is "exit=<status>", the command's own exit status, or "exit=killed".
Call 3, read what it printed:
${at} show ${name}
Set exitStatus to the number after "exit=" from call 2, or to -1 when that line is "exit=killed" or missing or when call 1 printed neither "start=ok" nor "start=busy".`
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


// The merge queue is the judge: it replays only this unit's commits onto main, runs make check
// (and the conformance gate for an area), and fast-forwards main only if everything passes.
async function mergeUnit(unit, critical, reviewerCount, area) {
  const prompt = `${read('PROMPT.md §4.5')}
${mergePrompt(unit, mergeCommand(unit, reviewerCount, area))}`
  // A merge helper that gave no answer may have left harness/merge-request going, so a second one is
  // asked once: its step 1 waits for that run, reads it if it merged, and starts the command otherwise.
  const merge = (await agent(prompt, { label: `merge ${unit}`, phase: 'Judge', schema: MERGE, ...helperFor(critical) }))
    || (await agent(prompt, { label: `merge-again ${unit}`, phase: 'Judge', schema: MERGE, ...helperFor(critical) }))
  return merge
}

// A unit that did not reach main must not leak into other units of the shard. Returns what
// revertOutcome says of the revert, for the result of the unit.
async function revertUnit(unit, critical) {
  const answer = await agent(
    `${read('PROMPT.md §2.4')}
${revertPrompt(unit)}`,
    { label: `revert ${unit}`, phase: 'Judge', schema: REVERT, ...helperFor(critical) })
  return revertOutcome(unit, answer)
}

// Statuses: merged | sendback (judged and failed: reverted, next round gets 2 reviewers) | lost (an
// agent died, hit a limit, or relayed nothing usable: the item goes back on the queue without
// counting as a failure) | refused (harness/merge-request refused the unit without judging it: the
// commits stay in the shard, and the supervisor clears the cause and bounds the retries by
// harness/CYCLE.md step 7, because running this workflow again cannot) | waiting-for-oracle.
// A unit is reverted only when a judge failed it, and its result says whether the revert succeeded.
async function finish(unit, base, critical, reviewerCount, area) {
  const merge = await mergeUnit(unit, critical, reviewerCount, area)
  const outcome = outcomeOf(merge)
  if (outcome === 'merged') return { ...base, status: 'merged' }
  if (outcome === 'sendback') {
    const undone = await revertUnit(unit, critical)
    return { ...base, status: 'sendback', reason: merge.reason, detail: merge.detail, ...undone }
  }
  if (outcome === 'refused') return { ...base, status: 'refused', stage: 'merge', ...unmerged(merge) }
  return { ...base, status: 'lost', stage: 'merge', ...unmerged(merge) }
}

// What a helper relays of the plain tools/conform run that runs the regression cases: the command's
// own exit status, the cases it printed as failing, and the count it printed of them.
const REGRESSED = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the number after "exit=" on the last line printed; -1 when there is no such line' },
    failing: { type: 'array', items: { type: 'string' }, description: 'the rest of every line that starts with "FAIL regression ", exactly as printed, in order' },
    printedCount: { type: 'boolean', description: 'false when no line of standard output starts with "conform: regression cases: "' },
    passed: { type: 'integer' },
    total: { type: 'integer' },
    detail: { type: 'string' },
  },
  required: ['exitStatus', 'failing', 'printedCount', 'passed', 'total'],
}
const regressionsCommand = area => `tools/conform --no-write --filter ${area}; echo "exit=$?"`
// The judge of the regression cases (PROMPT.md §4.1, §7.7): the gate of an area does not run them
// (fuzz/minimize/README.md, "Regression case"), so a merged group says nothing of its cases. A plain
// tools/conform over one area runs every case of the module after the probes. Returns {failing},
// empty when every case passes, or {problem} with the reason of a lost run. The probes of the area
// are not what is asked here, so the exit status 1 with every case passing is a pass.
async function regressionsOf(area, cases) {
  const command = regressionsCommand(area)
  const answer = await agent(
    `${read('PROMPT.md §7.3 and §7.7')}
${longRun(`regressions-${unit}`, command)}cd ${args.shardDir} and run: ${command}. Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line. Set failing to the case ids of the lines of standard output that start, at the first column, with "FAIL regression ": the id is the rest of such a line, exactly as printed and in order; an empty list when there is no such line. When a line of standard output starts with "conform: regression cases: ", it goes on "<passed>/<total> PASS": set printedCount to true and passed and total to those two numbers of the last such line. Otherwise set printedCount to false and passed and total to 0. Put the last line that starts with "conform:" in detail. Do not edit anything, do not commit, and do not retry.`,
    { label: `regressions ${unit}`, phase: 'Judge', schema: REGRESSED, ...helperFor(critical) })
  if (!answer) return { problem: { reason: `the helper that runs ${command} gave no answer, so whether the regression cases pass is not known` } }
  const detail = said(answer)
  if (answer.exitStatus !== 0 && answer.exitStatus !== 1) {
    return { problem: { reason: `tools/conform did not judge the regression cases of ${args.module} (relayed exit status ${JSON.stringify(answer.exitStatus)}; ${command})`, ...detail } }
  }
  const ids = answer.failing
  const named = id => typeof id === 'string' && id.startsWith(`${args.module}/`) && /^[A-Za-z0-9_][A-Za-z0-9_.-]*$/.test(id.slice(args.module.length + 1))
  if (answer.printedCount !== true || !Number.isInteger(answer.passed) || !Number.isInteger(answer.total) || !Array.isArray(ids) || !ids.every(named)
    || new Set(ids).size !== ids.length || answer.passed < 0 || answer.total < cases.length || answer.passed + ids.length !== answer.total
    || (answer.exitStatus === 0 && ids.length > 0)) {
    return { problem: { reason: `the report of the regression cases contradicts itself, the exit status ${answer.exitStatus}, or the ${cases.length} cases of the unit, which are among those tools/conform runs (printedCount ${JSON.stringify(answer.printedCount)}, passed ${JSON.stringify(answer.passed)}, total ${JSON.stringify(answer.total)}, failing ${JSON.stringify(ids)}; ${command})`, ...detail } }
  }
  return { failing: ids }
}

const unit = args.id
const critical = args.critical
const said = answer => (typeof answer.detail === 'string' && answer.detail ? { detail: answer.detail } : {})
const strings = list => Array.isArray(list) && list.every(entry => typeof entry === 'string')

phase('Fuzz')
const run = await agent(
  `${read('PROMPT.md §7.3 and §7.7')}Work only inside the shard worktree ${args.shardDir}. fuzz/minimize/README.md ("Commands") states the command of this prompt, its summary, and its exit statuses.
Run the differential fuzzer of the module ${args.module} for the seeds ${args.seedStart} to ${args.seedEnd}: fuzz/${args.module}/run --seeds ${args.seedStart} ${args.seedEnd}. It generates the cases in batches of 1000, runs each batch on Linux and through harness/oracle-request in the simulator, and compares by the rules of §7.3.
${detached(RUN_NAME, `fuzz/${args.module}/run --seeds ${args.seedStart} ${args.seedEnd}`)}
When the run printed its summary, a JSON object with the member "cases", at the end of what call 3 shows, set printedSummary to true and report from it, changing and judging nothing: cases and diffs as printed, diffFiles as the strings of "diff_files", simulatorCrashes as the "id" of every entry of "simulator_crashes", and unstable as the "id" of every entry of "unstable". Otherwise set printedSummary to false, cases and diffs to 0, the three lists to empty lists, and put the last lines it printed in detail. Do not run the minimizer, do not write, edit, or commit anything, and do not start the run a second time after it has exited.`,
  { label: `fuzz ${unit}`, phase: 'Fuzz', schema: RUN, ...helperFor(critical) })
if (!run) return { id: unit, module: args.module, reviewers: REVIEWERS, status: 'lost', stage: 'fuzz', reason: 'the helper that runs the fuzzer gave no answer; the run may still be going in the shard, and the next run of the item waits for it' }
const head = { id: unit, module: args.module, reviewers: REVIEWERS }
// Only the exit status of the run decides what it found (fuzz/minimize/README.md, "Commands").
if (run.exitStatus === 6) return { ...head, status: 'waiting-for-oracle', stage: 'fuzz', ...said(run) }
if (run.exitStatus !== 0 && run.exitStatus !== 1) {
  return { ...head, status: 'fuzz-failed', stage: 'fuzz', exitStatus: run.exitStatus, reason: `fuzz/${args.module}/run --seeds ${args.seedStart} ${args.seedEnd} exited with status ${JSON.stringify(run.exitStatus)}, which is no verdict (2: the command line or a file cannot be used; 4: a side failed; -1: it was killed)`, runOutput: RUN_OUTPUT, ...said(run) }
}
const differs = run.exitStatus === 1
if (run.printedSummary !== true || !Number.isInteger(run.cases) || !Number.isInteger(run.diffs) || !strings(run.diffFiles) || !strings(run.simulatorCrashes) || !strings(run.unstable)
  || (run.diffs > 0) !== differs || run.diffFiles.length !== run.diffs || new Set(run.diffFiles).size !== run.diffs
  || run.diffFiles.some(file => !/^[A-Za-z0-9_.\/+-]+\.json$/.test(file) || file.startsWith('-'))) {
  return { ...head, status: 'lost', stage: 'fuzz', reason: `the fuzz helper's report contradicts itself or the exit status ${run.exitStatus} of the run (printedSummary ${JSON.stringify(run.printedSummary)}, diffs ${JSON.stringify(run.diffs)}, ${Array.isArray(run.diffFiles) ? run.diffFiles.length : 'no'} diff files); ${RUN_OUTPUT} holds what the run printed`, ...said(run) }
}
const base = { ...head, cases: run.cases, diffs: run.diffs, simulatorCrashes: run.simulatorCrashes, unstable: run.unstable, runOutput: RUN_OUTPUT }

if (!differs) {
  // An earlier run of this id may have left its regression cases unmerged in the shard, because a
  // group had not merged or the merge was lost. That no case differs here says nothing of main: the
  // fix of a group that is refused or lost stays in the shard, where the fuzzer ran. So this run
  // submits nothing and names the state.
  const left = await commitsOf(unit, 'left', 'Judge', critical)
  if (left.problem) return { ...base, status: 'lost', stage: 'commit-check', ...left.problem }
  if (left.commits.length === 0) return { ...base, status: 'clean' }
  return {
    ...base, status: 'cases-unmerged', commits: left.commits,
    reason: `no case differs in the shard, and ${left.commits.length} commits of the unit ${unit} are not on main; the shard holds the fixes of groups that have not merged, so this run does not show that main holds them, and the unit was not submitted. Once harness/state/merge-log.jsonl shows every group ${unit}-<slug> of the earlier results merged, run in the shard: harness/merge-request --item ${unit} --reviewers ${REVIEWERS}`,
  }
}

phase('Minimize')
const minimizeCommand = `fuzz/minimize/minimize --module ${args.module} --work ${WORK} ${run.diffFiles.join(' ')}`
const minimized = await agent(
  `${read('PROMPT.md §7.3 and §7.7')}Work only inside the shard worktree ${args.shardDir}. fuzz/minimize/README.md ("Commands", "Regression case") states the command of this prompt, what it prints, and its exit statuses.
The fuzz run of the module ${args.module} over the seeds ${args.seedStart} to ${args.seedEnd} found ${run.diffs} differing cases. Minimize them: the minimizer runs them again, cuts those that still differ by delta debugging, and writes ${REGRESSIONS}/<case id>.json for each.
${detached(MINIMIZE_NAME, minimizeCommand)}
When the minimizer printed its result, a JSON object with the member "regressions", at the end of what call 3 shows, set printedResult to true, regressionCases to the strings of "regressions", and notDiffering to the strings of "not_differing", each exactly as printed. Otherwise set printedResult to false and both lists to empty lists, and put the last lines it printed in detail.
Call 4, only when exitStatus is 0 and "regressions" is not empty: commit the files of "regressions" exactly as the minimizer wrote them, by explicit path, with \`cd ${args.shardDir} && git add -- <paths>\` and then \`git commit -F - -- <paths> <<'EOF'\`. Write the commit message in the form of harness/commit-template.txt: a subject "[${args.milestone}][${args.module}] <summary>" of at most 72 characters, a blank line, a description of what the run found wrapped at 72 columns, a blank line, and the trailer "Item: ${unit}". The commit-msg hook rejects anything else. Set committed to true when this made a commit, and to false when git had nothing to commit because the files are committed as they are, or when the call was not made.
Call 5, only when exitStatus is 0:
cd ${args.shardDir} && git status --porcelain --untracked-files=all -- ${REGRESSIONS}; echo "exit=$?"
Set uncommitted to the number of lines it printed before its last line when that line is "exit=0", and to -1 otherwise or when the call was not made.
Do not write or edit any file yourself, do not change what the minimizer wrote, and do not start the minimizer a second time after it has exited.`,
  { label: `minimize ${unit}`, phase: 'Minimize', schema: MINIMIZED, ...helperFor(critical) })
if (!minimized) return { ...base, status: 'lost', stage: 'minimize', reason: 'the helper that runs the minimizer gave no answer; the minimizer may still be going in the shard, and the next run of the item waits for it' }
if (minimized.exitStatus === 6) return { ...base, status: 'waiting-for-oracle', stage: 'minimize', ...said(minimized) }
if (minimized.exitStatus !== 0) {
  return { ...base, status: 'fuzz-failed', stage: 'minimize', exitStatus: minimized.exitStatus, reason: `fuzz/minimize/minimize exited with status ${JSON.stringify(minimized.exitStatus)}, which is no result (2: the command line or a file cannot be used; 4: a side failed; -1: it was killed)`, ...said(minimized) }
}
const CASE_FILE = new RegExp(`^${REGRESSIONS}/[A-Za-z0-9_][A-Za-z0-9_.-]*\\.json$`)
const regressionCases = minimized.regressionCases
if (minimized.printedResult !== true || !strings(regressionCases) || !strings(minimized.notDiffering)
  || regressionCases.some(file => !CASE_FILE.test(file)) || new Set(regressionCases).size !== regressionCases.length
  || regressionCases.length + minimized.notDiffering.length !== run.diffs) {
  return { ...base, status: 'lost', stage: 'minimize', reason: `the minimize helper's report contradicts itself or the run: it must name ${run.diffs} cases in all, each regression case once as a file of ${REGRESSIONS}/ (printedResult ${JSON.stringify(minimized.printedResult)}, regressionCases ${JSON.stringify(regressionCases)}, notDiffering ${JSON.stringify(minimized.notDiffering)})`, ...said(minimized) }
}
if (minimized.uncommitted !== 0) {
  return { ...base, status: 'lost', stage: 'minimize', reason: `git status over ${REGRESSIONS} was relayed as ${JSON.stringify(minimized.uncommitted)} where only 0 lines say that every regression case is committed; what the minimizer wrote is still in the shard, and the next run of the item commits it`, ...said(minimized) }
}
if (regressionCases.length === 0) return { ...base, status: 'not-reproduced', notDiffering: minimized.notDiffering }
const found = { ...base, regressionCases, notDiffering: minimized.notDiffering }

phase('Group')
const AREA = new RegExp(`^${args.module}/[A-Za-z0-9_+-]+$`)
const grouped = await agent(
  `${read('PROMPT.md §7.3 and §7.7')}Work only inside the shard worktree ${args.shardDir} (cd there first).
The fuzzer of the module ${args.module} produced these minimized differing cases: ${JSON.stringify(regressionCases)}. fuzz/minimize/README.md ("Regression case") states their format and fuzz/${args.module}/README.md the operations. Read the cases and their recorded differences, not the implementation. Group the cases that plainly share a root cause, so that every case is in exactly one group; give each group a short slug (lower-case letters, digits, and hyphens) that no other group has and a one-sentence hint describing the symptom.
Name for each group its area, "${args.module}/<Area>": the one API area of the module that the behavior in which the cases differ belongs to. The areas are the directories of conformance/probes/${args.module}/, and docs/spec/${args.module}/<Area>.md is the memo of each. The fix of a group is judged by the gate of that area alone (tools/conform --gate --holdout --filter <Module>/<Area>), so the module's name alone is no area, and cases whose differing behavior belongs to two areas are two groups. Do not edit anything.`,
  { label: `group ${unit}`, phase: 'Group', schema: GROUPS, ...ROLES.spec })
if (!grouped) return { ...found, status: 'lost', stage: 'group', reason: 'the agent that groups the cases gave no answer' }
// A group the fix loop cannot judge, or a case no group holds, would end as it did in cycle 40
// (a reviewed fix refused by the merge queue) or as a case nobody fixes.
function unusable(groups) {
  if (!Array.isArray(groups) || groups.length === 0) return 'it names no group'
  const slugs = new Set()
  const held = []
  for (const group of groups) {
    if (typeof group.slug !== 'string' || !/^[a-z0-9]+(-[a-z0-9]+)*$/.test(group.slug)) return `the slug ${JSON.stringify(group.slug)} is not lower-case letters, digits, and single hyphens between them`
    if (slugs.has(group.slug)) return `two groups have the slug ${group.slug}`
    slugs.add(group.slug)
    if (typeof group.area !== 'string' || !AREA.test(group.area)) return `the area ${JSON.stringify(group.area)} of the group ${group.slug} is not ${args.module}/<Area>, the one area a gate judges`
    if (typeof group.hint !== 'string') return `the group ${group.slug} has no hint`
    if (!strings(group.cases) || group.cases.length === 0) return `the group ${group.slug} holds no case`
    held.push(...group.cases)
  }
  const stray = held.find(file => !regressionCases.includes(file))
  if (stray !== undefined) return `${JSON.stringify(stray)} is none of the regression cases`
  if (new Set(held).size !== held.length) return 'a case is in two groups or twice in one'
  const missing = regressionCases.find(file => !held.includes(file))
  if (missing !== undefined) return `no group holds ${missing}`
  return null
}
const problem = unusable(grouped.groups)
if (problem) return { ...found, status: 'lost', stage: 'group', reason: `the grouping cannot be used: ${problem}` }

// Each group is a unit of its own, judged by the gate of its area. The regression cases are in the
// shard's tree under this run's id, so the implementer and make conform read them there.
const fixes = await workflow('burndown', {
  milestone: args.milestone,
  shardDir: args.shardDir,
  groups: grouped.groups.map(group => ({
    id: `${unit}-${group.slug}`, module: args.module, area: group.area, probes: group.cases,
    hint: `${group.hint} Each of these is a regression case of the differential fuzzer (fuzz/minimize/README.md, "Regression case"): "case" holds the operations (fuzz/${args.module}/README.md), "expected" what the simulator recorded, and "linux" what Linux recorded. make conform FILTER=${group.area} runs the cases of the module after the probes and prints FAIL regression ${args.module}/<case id> for one that still differs.`,
    critical, reviewers: REVIEWERS,
  })),
})
const wanted = grouped.groups.map(group => `${unit}-${group.slug}`)
if (!Array.isArray(fixes) || fixes.length !== wanted.length || fixes.some((fix, i) => !fix || fix.id !== wanted[i] || typeof fix.status !== 'string')) {
  return { ...found, status: 'lost', stage: 'groups', reason: `the fix loop did not return one result for each of the groups ${JSON.stringify(wanted)}; the merge log says what became of each` }
}
// The regression cases are a unit that no group's merge carries: it is submitted once every fix is
// on main, without an area, since its files are no area's and the cases may belong to several.
if (fixes.some(fix => fix.status !== 'merged')) return { ...found, status: 'groups-unmerged', groups: fixes }
// Each merge took main back into the shard, so the shard now holds every fix that main holds. The
// gates judged the areas' probes; whether the cases still differ is judged here, before the merge.
const regressed = await regressionsOf(grouped.groups[0].area, regressionCases)
if (regressed.problem) return { ...found, status: 'lost', stage: 'regressions', groups: fixes, ...regressed.problem }
if (regressed.failing.length > 0) {
  return {
    ...found, status: 'cases-differ', groups: fixes, failing: regressed.failing,
    reason: `every group merged and tools/conform still prints FAIL regression for ${regressed.failing.join(', ')} in the shard, so the unit ${unit} was not submitted and its commits stay in the shard`,
  }
}
return finish(unit, { ...found, groups: fixes }, critical, REVIEWERS, null)
