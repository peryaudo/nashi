export const meta = {
  name: 'fuzz-loop',
  description: 'Differential fuzzing: run, minimize diffs, group by root cause, then the burndown fix loop',
  whenToUse: 'For BACKLOG items of kind fuzz. args: {milestone, shardDir, module, seedStart, seedEnd, critical, reviewers}.',
  phases: [{ title: 'Fuzz' }, { title: 'Implement' }, { title: 'Review' }, { title: 'Fix' }, { title: 'Judge' }],
}

const OPUS = 'claude-opus-5-5'
const FABLE = 'claude-fable-5-2'
const ROLES = {
  helper: { model: OPUS, agentType: 'nashi-helper' },
  spec: { model: FABLE, agentType: 'nashi-spec-author' },
}
const FUZZ = {
  type: 'object',
  properties: {
    cases: { type: 'integer' },
    diffs: { type: 'integer' },
    simulatorCrashes: { type: 'array', items: { type: 'string' } },
    oracleReachable: { type: 'boolean' },
    groups: {
      type: 'array',
      items: {
        type: 'object',
        properties: { id: { type: 'string' }, hint: { type: 'string' }, probes: { type: 'array', items: { type: 'string' } } },
        required: ['id', 'hint', 'probes'],
      },
    },
  },
  required: ['cases', 'diffs', 'simulatorCrashes', 'oracleReachable', 'groups'],
}

phase('Fuzz')
const run = await agent(
  `First read \`CLAUDE.md\`, then read the designated sections: PROMPT.md §7.7. Also read \`RULEBOOK.md\`.
Work only inside the shard worktree ${args.shardDir} (cd there first).
Run the differential fuzzer of the module ${args.module} for seeds ${args.seedStart} to ${args.seedEnd} in batches of 1000 cases through harness/oracle-request, and compare by the rules of §7.3. Minimize every differing case with fuzz/minimize and save it under conformance/regressions/${args.module}/. Group the minimized cases that plainly share a root cause; name each group ${args.module}/<short-slug>, list its regression cases, and give a one-sentence hint. Report inputs that crashed the simulator. Commit the regression cases by explicit path with messages starting "[${args.milestone}][${args.module}] ".`,
  { label: `fuzz ${args.module}`, phase: 'Fuzz', schema: FUZZ, ...ROLES.helper })
if (!run) return { status: 'failed', stage: 'fuzz' }
if (!run.oracleReachable) return { status: 'waiting-for-oracle', stage: 'fuzz' }
if (run.simulatorCrashes.length > 0) {
  await agent(
    `First read \`CLAUDE.md\`, then read the designated sections: PROMPT.md §7.7. Also read \`RULEBOOK.md\`.
Work only inside the shard worktree ${args.shardDir} (cd there first).
These fuzz inputs crashed the simulator: ${JSON.stringify(run.simulatorCrashes)}. Add exclusion rules to fuzz/${args.module}/Generator.swift so that this class of input is no longer generated, and commit by explicit path.`,
    { label: `exclude ${args.module}`, phase: 'Fuzz', ...ROLES.spec })
}
if (run.diffs === 0) return { status: 'clean', cases: run.cases, diffs: 0 }

const fixes = await workflow('burndown', {
  milestone: args.milestone,
  shardDir: args.shardDir,
  groups: run.groups.map(g => ({ ...g, module: args.module, critical: args.critical, reviewers: args.reviewers })),
})
return { status: 'fixed-groups', cases: run.cases, diffs: run.diffs, groups: fixes }
