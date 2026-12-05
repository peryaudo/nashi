export const meta = {
  name: 'app-bringup',
  description: 'Build a target app with nashi, tally unresolved symbols and unimplemented traps, convert them into API areas',
  whenToUse: 'For BACKLOG items of kind app. args: {milestone, shardDir, apps: [name]}. The supervisor adds the returned areas to BACKLOG.md and the undocumented symbols to docs/known-gaps.md.',
  phases: [{ title: 'Build' }, { title: 'Areas' }],
}

const FABLE = 'claude-fable-5-2'
const OPUS = 'claude-opus-5-5'
const ROLES = {
  helper: { model: OPUS, agentType: 'nashi-helper' },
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
  const tally = await agent(
    `First read \`CLAUDE.md\`, then read the designated sections: PROMPT.md §8.1 and §9.2. Also read \`PROMPT_AMENDMENTS.md\`.
Work only inside the shard worktree ${args.shardDir} (cd there first).
Build the target app ${app} (its pinned clone is under apps/${app}/src) with nashi build, without modifying its source. If it builds, launch it with nashi run and collect the unimplemented traps it reaches. Tally the unresolved symbols (with the module each belongs to and how often it is referenced) and the traps, and list other build errors verbatim. Do not edit anything and do not copy the app's source into this repository.`,
    { label: `build ${app}`, phase: 'Build', schema: TALLY, ...ROLES.helper })
  if (!tally) return { app, status: 'lost', stage: 'build' }
  const areas = await agent(
    `First read \`CLAUDE.md\`, then read the designated sections: PROMPT.md §7.5–7.6 and the row of §3 about undocumented APIs. Also read \`PROMPT_AMENDMENTS.md\` and \`RULEBOOK.md\`.
The target app ${app} needs these symbols that Nashi lacks: ${JSON.stringify(tally.unresolved)} and reaches these unimplemented APIs: ${JSON.stringify(tally.traps)}. For each symbol, confirm that it has a page in the official documentation. Group the documented ones into API areas of the granularity of §7.6 (id <Module>/<Area>, with the number of references). List symbols without a documentation page under undocumented; they are not implemented. Do not read implementation code and do not edit anything.`,
    { label: `areas ${app}`, phase: 'Areas', schema: AREAS, ...ROLES.spec })
  if (!areas) return { app, status: 'lost', stage: 'areas' }
  return { app, status: 'tallied', built: tally.built, launched: tally.launched, otherErrors: tally.otherErrors, areas: areas.areas, undocumented: areas.undocumented }
})

return results.map((r, i) => r || { app: args.apps[i], status: 'lost', stage: 'unknown' })
