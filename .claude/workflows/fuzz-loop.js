export const meta = {
  name: 'fuzz-loop',
  description: 'Differential fuzzing: run, minimize diffs, group by root cause, then the burndown fix loop',
  whenToUse: 'For BACKLOG items of kind fuzz. args: {milestone, shardDir, id, module, seedStart, seedEnd, critical, reviewers}. Simulator-crashing inputs are returned for the supervisor to queue a generator-exclusion task.',
  phases: [{ title: 'Fuzz' }, { title: 'Group' }, { title: 'Implement' }, { title: 'Review' }, { title: 'Fix' }, { title: 'Judge' }],
}

const FABLE = 'claude-fable-5-2'
const OPUS = 'claude-opus-5-5'
const ROLES = {
  helper: { model: OPUS, agentType: 'nashi-helper' },
  helperCritical: { model: FABLE, agentType: 'nashi-helper-critical' },
  spec: { model: FABLE, agentType: 'nashi-spec-author' },
}
const RUN = {
  type: 'object',
  properties: {
    cases: { type: 'integer' },
    diffs: { type: 'integer' },
    regressionCases: { type: 'array', items: { type: 'string' } },
    simulatorCrashes: { type: 'array', items: { type: 'string' } },
    oracleReachable: { type: 'boolean' },
    committed: { type: 'boolean' },
  },
  required: ['cases', 'diffs', 'regressionCases', 'simulatorCrashes', 'oracleReachable', 'committed'],
}
const GROUPS = {
  type: 'object',
  properties: {
    groups: {
      type: 'array',
      items: {
        type: 'object',
        properties: { slug: { type: 'string' }, hint: { type: 'string' }, probes: { type: 'array', items: { type: 'string' } } },
        required: ['slug', 'hint', 'probes'],
      },
    },
  },
  required: ['groups'],
}
const preface = `First read \`CLAUDE.md\`, then read the designated sections: PROMPT.md §7.3 and §7.7. Also read \`PROMPT_AMENDMENTS.md\` and \`RULEBOOK.md\`.\nWork only inside the shard worktree ${args.shardDir} (cd there first).\n`

phase('Fuzz')
const run = await agent(
  `${preface}
Run the differential fuzzer of the module ${args.module} for seeds ${args.seedStart} to ${args.seedEnd} in batches of 1000 cases through harness/oracle-request, compared by the rules of §7.3. Run fuzz/minimize on every differing case; it writes the minimized cases under conformance/regressions/${args.module}/. Commit those files unchanged, by explicit path. Write every commit message in the form of harness/commit-template.txt: a subject "[${args.milestone}][${args.module}] <summary>" of at most 72 characters, a blank line, a description of what changed and why wrapped at 72 columns, a blank line, and the trailer "Item: ${args.id}"; pass it with \`git commit -F - -- <paths> <<'EOF'\`. The commit-msg hook rejects anything else. Report the counts, the regression case files, and the inputs that crashed the simulator. Do not write or edit files yourself.`,
  { label: `fuzz ${args.module}`, phase: 'Fuzz', schema: RUN, ...(args.critical ? ROLES.helperCritical : ROLES.helper) })
if (!run) return { id: args.id, status: 'lost', stage: 'fuzz' }
if (!run.oracleReachable) return { id: args.id, status: 'waiting-for-oracle' }
const base = { id: args.id, module: args.module, cases: run.cases, diffs: run.diffs, simulatorCrashes: run.simulatorCrashes }
if (run.diffs === 0) return { ...base, status: 'clean' }

phase('Group')
const grouped = await agent(
  `${preface}
The fuzzer of the module ${args.module} produced these minimized differing cases: ${JSON.stringify(run.regressionCases)}. Read the cases and their recorded differences, not the implementation. Group the cases that plainly share a root cause; give each group a short slug and a one-sentence hint describing the symptom. Do not edit anything.`,
  { label: `group ${args.module}`, phase: 'Group', schema: GROUPS, ...ROLES.spec })
if (!grouped) return { ...base, status: 'lost', stage: 'group' }

// The regression cases were committed under this run's tag and are merged with the first group that passes;
// every group is judged by make conform over the whole module, which runs conformance/regressions/.
const fixes = await workflow('burndown', {
  milestone: args.milestone,
  shardDir: args.shardDir,
  groups: grouped.groups.map(g => ({
    id: `${args.id}-${g.slug}`, module: args.module, area: args.module, probes: g.probes, hint: g.hint,
    critical: args.critical, reviewers: 2,
  })),
})
return { ...base, status: 'fixed-groups', groups: fixes }
