export const meta = {
  name: 'app-bringup',
  description: 'Build a target app with nashi, tally unresolved symbols and unimplemented traps, convert them into API areas',
  whenToUse: 'For BACKLOG items of kind app. args: {milestone, shardDir, apps: [name]}. The supervisor adds the returned areas to BACKLOG.md and the undocumented symbols to docs/known-gaps.md.',
  phases: [{ title: 'Build' }, { title: 'Areas' }],
}

const FABLE = 'claude-fable-5-2'
const OPUS = 'claude-opus-5-5'
const SONNET = 'claude-sonnet-5-5'
const ROLES = {
  helper: { model: SONNET, agentType: 'nashi-helper' },
  spec: { model: FABLE, agentType: 'nashi-spec-author' },
}
const TALLY = {
  type: 'object',
  properties: {
    built: { type: 'boolean' },
    launched: { type: 'boolean' },
    unresolved: { type: 'array', items: { type: 'object', properties: { symbol: { type: 'string' }, module: { type: 'string' }, count: { type: 'integer' } }, required: ['symbol', 'count'] } },
    traps: { type: 'array', items: { type: 'object', properties: { api: { type: 'string' }, count: { type: 'integer' } }, required: ['api', 'count'] } },
    otherErrors: { type: 'array', items: { type: 'string' } },
    problem: { type: 'string', description: 'why harness/step app-build has no tally' },
  },
  required: ['built', 'launched', 'unresolved', 'traps', 'otherErrors'],
}
const AREAS = {
  type: 'object',
  properties: {
    areas: { type: 'array', items: { type: 'object', properties: { id: { type: 'string' }, references: { type: 'integer' }, symbols: { type: 'array', items: { type: 'string' } } }, required: ['id', 'references', 'symbols'] } },
    undocumented: { type: 'array', items: { type: 'string' } },
  },
  required: ['areas', 'undocumented'],
}

const results = await pipeline(args.apps, async app => {
  // The helper runs the one command and returns its JSON line unchanged (PROMPT_AMENDMENTS item 37 (c)).
  const tally = await agent(`Run this one command with the Bash tool and a timeout of 600000 ms, and nothing else: cd ${args.shardDir} && harness/step app-build ${app}
Return the one JSON line it prints as your answer, unchanged.`,
    { label: `build ${app}`, phase: 'Build', schema: TALLY, effort: 'low', ...ROLES.helper })
  if (!tally) return { app, status: 'lost', stage: 'build' }
  if (typeof tally.problem === 'string') return { app, status: 'lost', stage: 'build', reason: tally.problem }
  const areas = await agent(
    `First read \`CLAUDE.md\`, then read the designated sections: PROMPT.md §7.5–7.6 and the row of §3 about undocumented APIs. Also read \`PROMPT_AMENDMENTS.md\` and \`RULEBOOK.md\`.
The target app ${app} needs these symbols that Nashi lacks: ${JSON.stringify(tally.unresolved)} and reaches these unimplemented APIs: ${JSON.stringify(tally.traps)}. For each symbol, confirm that it has a page in the official documentation. Group the documented ones into API areas of the granularity of §7.6 (id <Module>/<Area>, with the number of references). List symbols without a documentation page under undocumented; they are not implemented. Do not read implementation code and do not edit anything.`,
    { label: `areas ${app}`, phase: 'Areas', schema: AREAS, ...ROLES.spec })
  if (!areas) return { app, status: 'lost', stage: 'areas' }
  return { app, status: 'tallied', built: tally.built, launched: tally.launched, otherErrors: tally.otherErrors, areas: areas.areas, undocumented: areas.undocumented }
})

return results.map((r, i) => r || { app: args.apps[i], status: 'lost', stage: 'unknown' })
