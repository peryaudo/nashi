export const meta = {
  name: 'nightly',
  description: 'The full run of every probe on main: re-baseline the passing lists, queue regressions',
  whenToUse: 'Started by the supervisor when main has advanced and the last nightly ended more than about 24 hours ago. args: {date} (YYYY-MM-DD). Returns the one JSON line of tools/nightly.',
  phases: [{ title: 'Nightly' }],
}

// SPDX-License-Identifier: Apache-2.0
const RUN = { type: 'object', properties: { exit: { type: 'integer' }, json: { type: 'string' }, tail: { type: 'string' } }, required: ['exit', 'tail'] }
const id = `nightly-${args.date}`
phase('Nightly')
const ran = await shell({ name: id, dir: '.', command: `tools/nightly ${args.date}`, phase: 'Nightly' })
try { return JSON.parse(ran.json) } catch { return { status: 'failed', item: id, reason: ran ? ran.tail.slice(-300) : 'no answer' } }
