export const meta = {
  name: 'area',
  description: 'One API area: spec, probes, oracle, implement, adversarial review, apply findings, land',
  whenToUse: 'BACKLOG items of kind area or baseline (PROMPT.md §7.6). args: {id, kind, goal, milestone}, id <Module>/<Area>. A baseline item writes memo, api-docs, probes and goldens and skips the implementation. Returns {status: landed|stuck|waiting-for-oracle, item, branch, reason}.',
  phases: [{ title: 'Start' }, { title: 'Spec and probes' }, { title: 'Oracle' }, { title: 'Work' }, { title: 'Review' }, { title: 'Land' }],
}

// SPDX-License-Identifier: Apache-2.0
const { id, kind, goal, milestone } = args
const slug = id.replaceAll('/', '_')
const wt = `.worktrees/${slug}`
const result = (status, reason) => ({ status, item: id, branch: `item/${slug}`, reason })
const RUN = { type: 'object', properties: { exit: { type: 'integer' }, json: { type: 'string' }, tail: { type: 'string' } }, required: ['exit', 'tail'] }
const run = (name, dir, command, phase) => agent(`Run one command and report how it ended.\nNAME: ${slug}-${name}\nDIR: ${dir}\nRUN: ${command}\nITEM: ${id}`,
  { agentType: 'nashi-runner', schema: RUN, effort: 'low', phase, label: `run: ${command.slice(0, 40)}` })
const baseline = kind === 'baseline'
// What the probe author is told of a quarantined probe, here and after every oracle step of fix.js.
const QUARANTINED = 'A probe listed in conformance/quarantine.txt, or for the holdout in conformance/goldens/_holdout/quarantine.txt, is never edited in place: the oracle refuses a golden for an id either list holds. Discard it with `tools/conform --discard <Module>/<Area>/<name>`, commit what the tool changed, and give up what it asked or ask it under a new name (ADR-0059, ADR-0075).'

phase('Start')
const started = await run('start', '.', `harness/item start ${id}`, 'Start')
if (!started || started.exit !== 0) return result('stuck', `harness/item start failed: ${started ? started.tail.slice(-300) : 'no answer'}`)

// The cold first build runs beside the spec author and the probe author.
phase('Spec and probes')
await parallel([
  () => run('build', wt, 'make build', 'Start'),
  async () => {
    await agent(`Write the spec memo, the api-docs entries and the API declarations of the area, and commit.${baseline ? ' This is a baseline area: write nothing under Sources/.' : ''}\nGoal of the item: ${goal}\nMilestone (for commit subjects): M${milestone}\nITEM: ${id}`,
      { agentType: 'nashi-spec-author', phase: 'Spec and probes', label: `spec: ${id}` })
    await agent(`Write the compile probes and the public and holdout probes of the area from its spec memo, and commit.\n${QUARANTINED}\nGoal of the item: ${goal}\nMilestone (for commit subjects): M${milestone}\nITEM: ${id}`,
      { agentType: 'nashi-probe-author', phase: 'Spec and probes', label: `probes: ${id}` })
  },
])

phase('Oracle')
// A probe this request quarantines is not repaired in place afterwards (QUARANTINED): the daemon would refuse its golden.
const oracle = await run('oracle', wt, `harness/oracle-request --area ${id}`, 'Oracle')
if (!oracle) return result('stuck', 'the oracle run gave no answer')
if (oracle.exit === 6) return result('waiting-for-oracle', 'the Mac is unreachable')
if (oracle.exit !== 0 && oracle.exit !== 1) return result('stuck', `oracle-refused (exit ${oracle.exit}): ${oracle.tail.slice(-300)}`)
// The commit step of every oracle request with 0 or 1, the same command as in fix.js: the root
// checkout's script run in the worktree, since a parked item branch may predate the script.
const committed = await run('goldens', wt, `../../harness/commit-goldens ${milestone} ${id}`, 'Oracle')
if (!committed || committed.exit !== 0) return result('stuck', `the goldens could not be committed: ${committed ? committed.tail.slice(-300) : 'no answer'}`)

// The review and its findings are fix.js's: a finding that names a holdout probe goes to the probe author alone.
return await workflow('fix', { id, kind, goal, milestone, started: true, baseline })
