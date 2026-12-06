export const meta = {
  name: 'fuzz-loop',
  description: 'Differential fuzzing: run, minimize diffs, group by root cause and area, the burndown fix loop, the run of the regression cases, then their merge',
  whenToUse: 'For BACKLOG items of kind fuzz. args: {milestone, shardDir, id, module, seedStart, seedEnd, critical, reviewers}. The fixes run as burndown units <id>-<slug>, each judged by the gate of the <Module>/<Area> its cases belong to, and their results are in groups, to be recorded one by one as results of burndown. The status is that of the unit <id>, the regression cases of conformance/regressions/<Module>/, which is queued only once every group has passed review and is queued (or merged) and tools/conform, run in the shard that holds every fix, has printed that every regression case of the module passes, and which the merge daemon judges only after the request of every group has merged. Every result that read the run carries cases, diffs, simulatorCrashes (the ids of the cases that ended the simulator host, s<seed> being the case the generator makes of that seed: queue a generator-exclusion task for them), unstable, and runOutput (the file in the shard that holds what the run printed, with those cases in full). Result statuses: queued (the unit passed review and is a request of harness/merge-daemon, named by requestId: nothing is recorded until the result of the daemon, harness/state/merge-results/<requestId>.json, is there, whose status is merged, sendback, refused, or lost as described here, with reverted and revertProblem in a sendback, which the daemon reverted, or groups-unmerged, named in unmerged, when the request of a group did not merge, so the daemon did not judge the unit, and which is recorded as harness/CYCLE.md step 7 says); clean (no case differs and the shard holds no unmerged commit of the unit); merged (the regression cases are on main, after every group); groups-unmerged (at least one group did not pass review or was not queued, so the unit was not submitted and its commits stay in the shard: bring each group to main as its own burndown result says); cases-differ (every group passed review and the cases listed in failing still differ in the shard, as tools/conform printed: a fix did not change what its case shows, so it counts as a failure of the item, the unit was not submitted, its commits stay in the shard, and the next run of the id finds the cases again and fixes again); cases-unmerged (no case differs in the shard, and the commits listed in commits, regression cases an earlier run of the id committed, are not on main: the run was made on the shard, whose tree holds the fixes of groups that have not merged, so it does not show that main holds them, nothing was submitted, and running the workflow again does not clear it: when the merge log shows every group of the earlier results merged, submit the unit in the shard with harness/merge-request --item <id> --reviewers 1, as harness/CYCLE.md step 7 does for a refused unit); sendback (the unit was judged and failed, counts as a failure, and reverted: when the result has reverted false, harness/item revert is not known to have succeeded, the commits of the unit may still be in the shard, and the item must not run again until what revertProblem says has been done there); lost (an agent gave no usable answer, or what it relayed contradicts itself, or regression cases are uncommitted, or tools/conform gave no verdict on the regression cases: not judged, the item stays queued); refused (harness/merge-request refused the unit without judging it: its commits stay in the shard, it is not a failure and never recorded as merged, and running the workflow again does not clear it: follow harness/CYCLE.md step 7); waiting-for-oracle (the run or the minimizer exited with status 6: the batch stays queued and the item goes back on the queue uncounted); fuzz-failed (the run or the minimizer, named by stage, exited with a status that is no verdict, given as exitStatus with what it printed in detail: not a failure of the item, and it is not launched again until the cause is gone); not-reproduced (cases differed in the run and none differed when the minimizer ran them again, listed in notDiffering: nothing was written and nothing is fixed).',
  phases: [{ title: 'Fuzz' }, { title: 'Minimize' }, { title: 'Group' }, { title: 'Implement' }, { title: 'Review' }, { title: 'Fix' }, { title: 'Judge' }],
}

const FABLE = 'claude-fable-5-2'
const OPUS = 'claude-opus-5-5'
const SONNET = 'claude-sonnet-5-5'
const ROLES = {
  helper: { model: SONNET, agentType: 'nashi-helper' },
  helperCritical: { model: SONNET, agentType: 'nashi-helper-critical' },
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
// The work directory of the fuzz run and the minimizer, and the file that keeps what the fuzz run
// printed: harness/step fuzz runs it as the run fuzz-<id with every other character made "_">
// (fuzz/minimize/README.md, "Commands").
const slugOfId = args.id.replace(/[^A-Za-z0-9_.-]/g, '_')
const WORK = `.build/fuzz/${args.module}/seeds-${args.seedStart}-${args.seedEnd}`
const RUN_OUTPUT = `${args.shardDir}/.harness/step/fuzz-${slugOfId}/out`
const REGRESSIONS = `conformance/regressions/${args.module}`

// What harness/step fuzz prints of fuzz/<Module>/run: the command's own exit status and the fields of
// the summary it printed.
const RUN = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the exit status of the run; -1 when it was killed' },
    printedSummary: { type: 'boolean', description: 'false when the run did not end by printing a JSON object that has the member "cases"' },
    cases: { type: 'integer' },
    diffs: { type: 'integer' },
    diffFiles: { type: 'array', items: { type: 'string' }, description: 'the strings of "diff_files", exactly as printed, in order' },
    simulatorCrashes: { type: 'array', items: { type: 'string' }, description: 'the "id" of every entry of "simulator_crashes", in order' },
    unstable: { type: 'array', items: { type: 'string' }, description: 'the "id" of every entry of "unstable", in order' },
    output: { type: 'string' },
    detail: { type: 'string' },
    pending: { type: 'boolean' },
    run: { type: 'string' },
  },
  required: ['exitStatus', 'printedSummary', 'cases', 'diffs', 'diffFiles', 'simulatorCrashes', 'unstable'],
}
// What harness/step minimize prints of fuzz/minimize/minimize and of the commit of what it wrote.
const MINIMIZED = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the exit status of the minimizer; -1 when it was killed' },
    printedResult: { type: 'boolean', description: 'false when the minimizer did not end by printing a JSON object that has the member "regressions"' },
    regressionCases: { type: 'array', items: { type: 'string' }, description: 'the strings of "regressions", exactly as printed, in order' },
    notDiffering: { type: 'array', items: { type: 'string' }, description: 'the strings of "not_differing", exactly as printed, in order' },
    committed: { type: 'boolean', description: 'true only when the step made a commit' },
    uncommitted: { type: 'integer', description: 'what git status lists below conformance/regressions/<Module> after the commit; -1 when not counted' },
    detail: { type: 'string' },
    pending: { type: 'boolean' },
    run: { type: 'string' },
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

// A helper runs the one command it is given and returns the JSON line it printed unchanged
// (PROMPT_AMENDMENTS item 37 (b), (c)): harness/step decides what the output of a command means, and
// the workflow branches on the parsed line. A step that runs long prints "pending" with the name of
// its run, and another helper is given `harness/step wait <run>`, at most STEP_ROUNDS times.
const STEP_ROUNDS = 500
const STEP_RUN = /^[A-Za-z0-9_.-]+$/
const stepPrompt = command => `Run this one command with the Bash tool and a timeout of 600000 ms, and nothing else: cd ${args.shardDir} && harness/step ${command}
Return the one JSON line it prints as your answer, unchanged.`
async function step(command, options, critical) {
  const ask = (text, label) => agent(stepPrompt(text), { label, phase: options.phase, schema: options.schema, effort: 'low', ...helperFor(critical) })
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
async function queueUnit(unit, critical, reviewerCount, area, baseline, after) {
  const command = `queue-merge --item ${unit} --reviewers ${reviewerCount}${area ? ` --area ${area}` : ''}${baseline ? ' --baseline' : ''}${after && after.length ? ` --after ${after.join(',')}` : ''}`
  return (await step(command, { label: `merge ${unit}`, phase: 'Judge', schema: QUEUED }, critical))
    || (await step(command, { label: `merge-again ${unit}`, phase: 'Judge', schema: QUEUED }, critical))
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
// What harness/step commits prints: the exit status of `harness/item commits <unit>` and the names it
// printed, so that a failure of harness/item is never read as a unit without commits.
const COMMITS = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the exit status of harness/item commits, -1 when harness/step could not read what it printed' },
    commits: { type: 'array', items: { type: 'string' }, description: 'the commit names harness/item printed, in order' },
    detail: { type: 'string' },
  },
  required: ['exitStatus', 'commits'],
}

// The unmerged commits of the shard that carry the unit's trailer: {commits, detail}, or {problem}
// with the reason of a lost unit when the list could not be had. when names the moment for the label.
async function commitsOf(unit, when, phase, critical) {
  const listed = await step(`commits ${unit}`, { label: `commits ${when} ${unit}`, phase, schema: COMMITS }, critical)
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


// A unit that did not reach main must not leak into other units of the shard. Returns what
// revertOutcome says of the revert, for the result of the unit.
async function revertUnit(unit, critical) {
  const answer = await step(`revert ${unit}`, { label: `revert ${unit}`, phase: 'Judge', schema: REVERT }, critical)
  return revertOutcome(unit, answer)
}

// Statuses: queued (the unit passed review and is a request of harness/merge-daemon, whose result is
// merged, sendback, refused, lost, or groups-unmerged when a request of after did not merge) | lost (an agent died, hit a limit, or relayed nothing usable:
// the item goes back on the queue without counting as a failure), and the statuses of the stages
// before the merge. A unit is reverted only when a judge failed it, and the result says whether the
// revert succeeded: before the merge here, after it by the daemon.
async function finish(unit, base, critical, reviewerCount, area, after) {
  return queuedOutcome(await queueUnit(unit, critical, reviewerCount, area, false, after), base)
}

// What harness/step regressions prints of the plain tools/conform run that runs the regression cases:
// the command's own exit status, the cases it printed as failing, and the count it printed of them.
const REGRESSED = {
  type: 'object',
  properties: {
    exitStatus: { type: 'integer', description: 'the number after "exit=" on the last line printed; -1 when there is no such line' },
    failing: { type: 'array', items: { type: 'string' }, description: 'the rest of every line that starts with "FAIL regression ", exactly as printed, in order' },
    printedCount: { type: 'boolean', description: 'false when no line of standard output starts with "conform: regression cases: "' },
    passed: { type: 'integer' },
    total: { type: 'integer' },
    detail: { type: 'string' },
    pending: { type: 'boolean' },
    run: { type: 'string' },
  },
  required: ['exitStatus', 'failing', 'printedCount', 'passed', 'total'],
}
const regressionsCommand = area => `tools/conform --no-write --filter ${area}`
// The judge of the regression cases (PROMPT.md §4.1, §7.7): the gate of an area does not run them
// (fuzz/minimize/README.md, "Regression case"), so a merged group says nothing of its cases. A plain
// tools/conform over one area runs every case of the module after the probes. Returns {failing},
// empty when every case passes, or {problem} with the reason of a lost run. The probes of the area
// are not what is asked here, so the exit status 1 with every case passing is a pass.
async function regressionsOf(area, cases) {
  const command = regressionsCommand(area)
  const answer = await step(`regressions ${area}`, { label: `regressions ${unit}`, phase: 'Judge', schema: REGRESSED }, critical)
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
const run = await step(`fuzz --module ${args.module} --item ${unit} --seeds ${args.seedStart} ${args.seedEnd}`, { label: `fuzz ${unit}`, phase: 'Fuzz', schema: RUN }, critical)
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
const minimized = await step(`minimize --module ${args.module} --work ${WORK} --item ${unit} --milestone ${args.milestone} ${run.diffFiles.join(' ')}`, { label: `minimize ${unit}`, phase: 'Minimize', schema: MINIMIZED }, critical)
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
// The regression cases are a unit that no group's merge carries, queued without an area, since its
// files are no area's and the cases may belong to several. A group that passed review is a request of
// the merge daemon with its commits in the shard; the unit is queued after those requests, and the
// daemon judges it only once each of them has merged (harness/merge-daemon, "after"), so it goes to
// main only after every group, and otherwise its result is groups-unmerged.
const pendingGroup = fix => fix.status === 'queued' && typeof fix.requestId === 'string' && REQUEST_ID.test(fix.requestId)
if (fixes.some(fix => fix.status !== 'merged' && !pendingGroup(fix))) return { ...found, status: 'groups-unmerged', groups: fixes }
// The shard holds the commit of every group, so the cases run against every fix. The gates judge the
// areas' probes; whether the cases still differ is judged here, before the unit is queued.
const regressed = await regressionsOf(grouped.groups[0].area, regressionCases)
if (regressed.problem) return { ...found, status: 'lost', stage: 'regressions', groups: fixes, ...regressed.problem }
if (regressed.failing.length > 0) {
  return {
    ...found, status: 'cases-differ', groups: fixes, failing: regressed.failing,
    reason: `every group passed review and tools/conform still prints FAIL regression for ${regressed.failing.join(', ')} in the shard, so the unit ${unit} was not submitted and its commits stay in the shard`,
  }
}
return finish(unit, { ...found, groups: fixes }, critical, REVIEWERS, null, fixes.filter(pendingGroup).map(fix => fix.requestId))
