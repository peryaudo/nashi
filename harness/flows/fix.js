export const meta = {
  name: 'fix',
  description: 'One fix, fuzz or app item: build, implement (or run), review, apply findings, land',
  whenToUse: 'BACKLOG items of kind fix, fuzz or app. args: {id, kind, goal, milestone}. Returns {status: landed|stuck|blocked|waiting-for-oracle|conflict-limit, item, branch, reason, forPlanner?} (harness/item-result.md, version 1). The area workflow runs it for its implement-review-land part.',
  phases: [{ title: 'Start' }, { title: 'Work' }, { title: 'Review' }, { title: 'Land' }],
}

// SPDX-License-Identifier: Apache-2.0
// Run by harness/run-flow. Every agent step is a fresh session (harness/agent-run); every command
// is a shell step the driver runs itself. Models come from the agent definitions.
const { id, kind, goal, milestone } = args
const slug = id.replaceAll('/', '_')
const wt = `.worktrees/${slug}`
// What the planner gets back (a fuzz or app run's result, review findings a carrier may not answer).
let forPlanner
const result = (status, reason, more) => ({ status, item: id, branch: `item/${slug}`, reason, ...(forPlanner ? { forPlanner } : {}), ...more })

const WORK = {
  type: 'object',
  properties: {
    summary: { type: 'string', description: 'one or two sentences: what was committed' },
    probeFindings: { type: 'array', items: { type: 'string' }, description: 'what only a change of a probe, a golden or the memo coverage can settle; empty when nothing' },
    areas: { type: 'array', items: { type: 'string' }, description: 'probe author only: every <Module>/<Area> whose probes changed' },
    cappedCommand: { type: 'string', description: 'a command that hit the four-minute cap and must be run by the flow; empty when none' },
  },
  required: ['summary'],
}
const REVIEW = {
  type: 'object',
  properties: { findings: { type: 'array', items: { type: 'object', properties: {
    file: { type: 'string' }, line: { type: 'integer' }, problem: { type: 'string' }, mustFix: { type: 'boolean' }, where: { type: 'string', enum: ['code', 'probe', 'other'] },
  }, required: ['file', 'problem', 'mustFix', 'where'] } } },
  required: ['findings'],
}

let step = 0
const run = (dir, command, phase, capture = false) => shell({ name: `${slug}-${++step}`, dir, command, phase, capture })
const worker = (agentType, task, phase) => agent(`${task}\nMilestone (for commit subjects): M${milestone}\nITEM: ${id}`, { agentType, schema: WORK, phase, label: `${agentType.replace('nashi-', '')}: ${id}` })
// What the probe author is told about discard and repair, the same text as in area.js.
const QUARANTINED = 'A probe listed in conformance/quarantine.txt, or for the holdout in conformance/goldens/_holdout/quarantine.txt, is never edited in place: the oracle refuses a golden for an id either list holds. Discard it with `tools/conform --discard <Module>/<Area>/<name>`, commit what the tool changed, and give up what it asked or ask it under a new name (ADR-0059, ADR-0075). For an unquarantined probe that crashed or timed out, repair it in place or discard it with the same command. Discard only if the last cached answer for the current source was a crash or timeout, no request for the probe or its area is outstanding, and neither set has ever held a golden or a passing line for the id, including in the history of the branch and main (ADR-0108, ADR-0109). Repair in place a probe that did not build.'
const parsed = ran => { try { return JSON.parse(ran.json) } catch { return null } }
// Path reports follow harness/land-result.md, version 1.
const validPaths = report => report.item === id && typeof report.protected === 'boolean' &&
  Array.isArray(report.paths) && report.paths.length > 0 && new Set(report.paths).size === report.paths.length &&
  report.paths.every(p => typeof p === 'string' && !p.includes('\0') && p.split('/').every(s => s && s !== '.' && s !== '..'))

const author = (task, phase) => worker('nashi-probe-author', `${task}\n${QUARANTINED}`, phase)

// oracle/README.md, "Result". oracle-request prints a single, multiline document.
function oraclePath(ran) {
  try {
    const reply = JSON.parse(ran.output || ran.json || ran.tail)
    if ('holdout_result' in reply) {
      const path = reply.holdout_result
      return typeof path === 'string' && path.trim() ? path : null
    }
    if (typeof reply.id === 'string' && /^[a-zA-Z0-9_-]+$/.test(reply.id)) return `oracle/results/${reply.id}.json`
  } catch {}
  return null
}

let lastOraclePaths = args.initial ? [oraclePath(args.initial.oracle)] : []
const checkGoldens = phase => run(wt, 'tools/conform --goldens', phase, true)

// harness/repair-sources.md, version 2. A key identifies the probe and both
// committed trees of its area. A holdout probe's label names only its area.
async function repairSources(phase) {
  const ran = await run(wt, '../../harness/repair-sources', phase, true)
  if (!ran || ran.exit !== 0 || typeof ran.output !== 'string') return null
  const sources = new Map()
  const publicIds = new Set()
  for (const line of ran.output.split('\n')) {
    const match = line.match(/^([0-9a-f]{64}) ([A-Za-z][A-Za-z0-9_]*\/[A-Za-z][A-Za-z0-9_]*(\/[A-Za-z0-9_]+)?)$/)
    if (!match || sources.has(match[1])) return null
    const [, key, label, name] = match
    if (name && publicIds.has(label)) return null
    if (name) publicIds.add(label)
    sources.set(key, label)
  }
  return sources
}

const PROBE_REPEAT = 'The previous repair changed nothing of this failure. Each named probe must be changed, discarded with `tools/conform --discard` when allowed below, or answered with the reason it cannot be.'

async function requireGoldens(phase, check) {
  let previous = new Map()
  while (check && check.exit === 1) {
    if (lastOraclePaths.includes(null)) return result('stuck', `missing oracle result path after tools/conform --goldens failed:\n${check.tail}`)
    const missing = await repairSources(phase)
    if (!missing) return result('stuck', 'harness/repair-sources gave no valid answer')
    const repeated = new Set()
    const warned = new Map()
    for (const [key, label] of missing) {
      if (previous.get(key)) return result('stuck', `golden still missing after repair, committed area trees unchanged for ${label}`)
      if (previous.has(key)) repeated.add(label)
      warned.set(key, previous.has(key))
    }
    previous = warned

    const source = lastOraclePaths.length
      ? `Read the full oracle results (from the repository root):\n${lastOraclePaths.join('\n')}`
      : 'No oracle request has run yet.'
    const repaired = await author(`Discard each quarantined probe from the request. For the others, repair in place any probe that did not build. Repair or discard a probe that crashed or timed out under the conditions below.
Commit and return in areas every Module/Area needing an oracle request, including any still missing goldens.
${repeated.size ? PROBE_REPEAT + ' Repeated: ' + [...repeated].join(', ') : ''}
${source}
tools/conform --goldens:
${check.output || check.tail}`, phase)
    const ended = await requestGoldens(phase, repaired.areas)
    if (ended) return ended
    check = await checkGoldens(phase)
  }
  if (!check) return result('stuck', 'tools/conform --goldens gave no answer')
  if (check.exit !== 0) return result('stuck', `tools/conform --goldens failed (exit ${check.exit}):\n${check.tail}`)
  return null
}

// Compare only the two committed trees across a repair. No probe paths enter the run log.
async function requestArea(phase, area, oracle) {
  let previous
  let warned = false
  for (;;) {
    oracle ??= await run(wt, `harness/oracle-request --area ${area}`, phase, true)
    const path = oracle?.exit === 2 && oraclePath(oracle)
    if (!path) return { oracle }

    const head = await run(wt, 'git rev-parse --verify HEAD', phase, true)
    if (head?.exit !== 0 || typeof head.output !== 'string' || !/^(?:[0-9a-f]{40}|[0-9a-f]{64})$/.test(head.output)) {
      return { ended: result('stuck', 'git rev-parse could not identify the commit before repair') }
    }
    if (previous) {
      const diff = await run(wt, `git diff --quiet --no-ext-diff ${previous} ${head.output} -- conformance/probes/${area} conformance/holdout/${area}`, phase)
      if (diff?.exit !== 0 && diff?.exit !== 1) return { ended: result('stuck', 'git diff could not compare the committed probe trees') }
      if (warned && diff.exit === 0) return { ended: result('stuck', `oracle refused ${area} again, committed probe trees unchanged`) }
      warned = diff.exit === 0
    }
    previous = head.output
    await author(`The oracle refused ${area}. Read the full result from the repository root:
${path}
${warned ? PROBE_REPEAT : ''}
If the error points to a declaration report, read it in the item worktree. Resolve conflicting top-level declarations without changing what the probes ask.
Repair the probe tree and commit. Never delete a probe by hand. For a case collision, preserve the question and use git mv to give the new probe without a golden or passing line a distinct name, updating its function name as needed. The flow will request ${area} again.`, phase)
    oracle = null
  }
}

async function requestGoldens(phase, areas = [], refused) {
  if (!Array.isArray(areas) || !areas.every(a => typeof a === 'string' && /^[A-Za-z][A-Za-z0-9_]*\/[A-Za-z][A-Za-z0-9_]*$/.test(a))
      || new Set(areas).size !== areas.length) return result('stuck', 'invalid or duplicate oracle area from the probe author')
  const paths = []
  for (const area of areas) {
    const { oracle, ended } = await requestArea(phase, area, refused)
    if (ended) return ended
    if (!oracle) return result('stuck', 'the oracle run gave no answer')
    if (oracle.exit === 6) return result('waiting-for-oracle', 'the Mac is unreachable')
    if (oracle.exit !== 0 && oracle.exit !== 1) return result('stuck', `oracle-refused (exit ${oracle.exit}): ${oracle.tail.slice(-300)}`)
    // A parked item branch may predate the commit script. Use the root checkout's.
    const committed = await run(wt, `../../harness/commit-goldens ${milestone} ${area}`, phase)
    if (!committed || committed.exit !== 0) return result('stuck', `the goldens of ${area} could not be committed: ${committed ? committed.tail.slice(-300) : 'no answer'}`)
    paths.push(oraclePath(oracle))
  }
  if (paths.length) lastOraclePaths = paths
  return null
}

async function probes(findings, phase) {
  const authored = await author(`Answer these findings in the probes or the spec memo of the item (repair, add, or say why not), and commit.\n${JSON.stringify(findings)}`, phase)
  const ended = await requestGoldens(phase, authored.areas)
  if (ended) return ended
  const blocked = await requireGoldens(phase, await checkGoldens(phase))
  if (blocked) return blocked
  return implement(`Probes of the item changed and the oracle answered them again. Make the public probes pass, bring the memo in line, and commit.\nGoal of the item: ${goal}`, phase, true)
}

// { held: the indexes of the findings that name a holdout probe } or, when the check gave no valid
// answer, { reason } with the end of its output, which is the script's stderr (it prints nothing on
// stdout then, and no finding text on stderr), so each cause reads differently. The flow's own step checks,
// since it may read the holdout; the root checkout's script runs in the worktree, as commit-goldens
// does. The findings reach it in the file the reviewer wrote with the Write tool; the command
// carries only their digest, which the script and then this check hold the findings read to
// (harness/review-findings.md, version 3; sort() orders the keys by UTF-16 code units).
const FINDINGS_FILE = `${wt}/conformance/holdout/.review-findings.json`
const canonical = v => Array.isArray(v) ? '[' + v.map(canonical).join(',') + ']'
  : v !== null && typeof v === 'object' ? '{' + Object.keys(v).sort().map(k => JSON.stringify(k) + ':' + canonical(v[k])).join(',') + '}'
  : String(JSON.stringify(v))
const digest = text => {
  let h = 0xcbf29ce484222325n
  for (let i = 0; i < text.length; i++) h = ((h ^ BigInt(text.charCodeAt(i))) * 0x100000001b3n) & 0xffffffffffffffffn
  return h.toString(16).padStart(16, '0')
}
async function namingHoldout(findings, phase) {
  const expected = digest(canonical(findings))
  const ran = await run(wt, `../../harness/findings-holdout ${expected}`, phase)
  if (!ran) return { reason: 'the runner gave no answer' }
  if (ran.exit !== 0) return { reason: `exit ${ran.exit}: ${String(ran.tail).slice(-300)}` }
  const answer = parsed(ran)
  const valid = answer && answer.count === findings.length && answer.digest === expected && Array.isArray(answer.holdout)
    && answer.holdout.every(i => Number.isInteger(i) && i >= 0 && i < findings.length)
  return valid ? { held: answer.holdout } : { reason: 'exit 0 with an answer whose count, indexes or digest are not those of the findings given' }
}

// A fix item whose branch changes Sources/ commits no probe, golden or memo of an area not in
// conformance/TARGET_AREAS.txt (ADR-0055 (b) 2): its where=probe findings of such an
// area go to the planner, who queues a baseline item of the area. A finding's area is that of the
// probe, golden or memo its file lies in; any other file names no area (a fix item's id need not be
// one), so such a finding is not of an unlisted area and goes to the probe author. A step answers
// from the worktree with harness/carrier-areas: { sources, listed }, or { reason } when it gave no
// valid answer.
const AREA_OF_FILE = /(?:^|\/)(?:conformance\/(?:probes|holdout|goldens(?:\/_holdout)?|regressions)\/([A-Za-z0-9_][^/\s]*)\/([A-Za-z0-9_][^/\s]*)\/|docs\/spec\/([A-Za-z0-9_][^/\s]*)\/([A-Za-z0-9_][^/\s]*)\.md$)/
const areaOf = finding => {
  const m = String(finding.file).match(AREA_OF_FILE)
  return m ? (m[1] ? `${m[1]}/${m[2]}` : `${m[3]}/${m[4]}`) : null
}
async function carrierAreas(phase) {
  const ran = await run(wt, '../../harness/carrier-areas', phase)
  if (!ran) return { reason: 'the runner gave no answer' }
  if (ran.exit !== 0) return { reason: `exit ${ran.exit}: ${String(ran.tail).slice(-300)}` }
  const answer = parsed(ran)
  const valid = answer && typeof answer.sources === 'boolean' && Array.isArray(answer.listed) && answer.listed.every(a => typeof a === 'string')
  return valid ? answer : { reason: 'exit 0 with an answer that is not {sources, listed}' }
}

async function implement(task, phase, afterProbes = false) {
  const findings = []
  let prompt = task
  for (;;) {
    const done = await worker('nashi-implementer', prompt, phase)
    if (!done || typeof done.summary !== 'string') return result('stuck', 'the implementer gave no valid answer')
    if (done.probeFindings) findings.push(...done.probeFindings)
    const command = done.cappedCommand
    if (command === undefined || command === '') break
    if (typeof command !== 'string' || !command.trim()) return result('stuck', 'invalid capped command')
    const ran = await shell({ name: `${slug}-${++step}`, dir: wt, command, phase, asImplementer: true })
    const status = ran.stopped || `exit ${ran.exit}`
    const outcome = ran.refusal ? `refused by the hook, did not run:\n${ran.refusal}` : `${status}\n${ran.tail}`
    prompt = `${task}\nContinue from the previous implementer's work. Use the result below to finish the task and fix any failure. Respect any hook refusal.\nCapped command: ${JSON.stringify(command)}\n${outcome}`
  }
  if (!afterProbes && findings.length) return probes(findings, phase)
  return null
}

if (!args.started) {
  phase('Start')
  // Check stdout separately from diagnostics before the runner combines them.
  const start = `worktree=$(harness/item start ${id}) || { code=$?; echo "$worktree"; exit "$code"; }; ` +
    `[[ -n "$worktree" ]] || { echo "no worktree printed"; exit 1; }; ` +
    `[[ "$worktree" == "$PWD/${wt}" && ! -L "$worktree" && -f "$worktree/.git" ]] || { echo "expected worktree ${wt}"; exit 1; }`
  const started = await run('.', start, 'Start')
  if (!started) return result('stuck', 'harness/item start gave no answer')
  if (started.exit !== 0) return result('stuck', `harness/item start failed (exit ${started.exit}): ${started.tail.slice(-300)}`)
  // A build failure in the started worktree is for the implementer to fix.
  const built = await run(wt, 'make build', 'Start')
  if (!built) return result('stuck', 'the first build gave no answer')
}

if (args.refused) {
  const ended = await requestGoldens('Oracle', [id], args.refused)
  if (ended) return ended
}
// A standalone fix can resume a parked branch with probes still awaiting goldens.
const initialPhase = args.initial || args.refused ? 'Oracle' : 'Start'
const blocked = await requireGoldens(initialPhase, args.initial ? args.initial.check : await checkGoldens(initialPhase))
if (blocked) return blocked
phase('Work')
if (kind === 'fuzz' || kind === 'app') {
  // The goal names the command of the run between backquotes; its result is the planner's.
  const command = (goal.match(/`([^`]+)`/) || [])[1]
  if (!command) return result('stuck', 'the goal of a fuzz or app item must name its command between backquotes')
  const ran = await run(wt, command, 'Work')
  if (!ran) return result('stuck', 'the run gave no answer')
  forPlanner = { item: id, exit: ran.exit, result: ran.json || ran.tail.slice(-1500) }
} else if (!args.baseline) {
  const ended = await implement(`Do the item: implement it in the item worktree and commit.\nGoal of the item: ${goal}`, 'Work')
  if (ended) return ended
}

// ADR-0122. Two successive repeats mean the worker between them already got the warning.
function judgeHistory() {
  const seen = new Set()
  let previous
  let warned = false
  return current => {
    const key = JSON.stringify([...current].sort())
    const repeat = seen.has(key) || (previous !== undefined && [...previous].every(unit => current.has(unit)))
    seen.add(key)
    previous = current
    if (repeat && warned) return 'stuck'
    warned = repeat
    return repeat ? 'warn' : 'new'
  }
}

// harness/check-signature.md, version 1. Use the root command even on parked branches.
const quote = file => "'" + file.replaceAll("'", "'\\''") + "'"
async function judgeFailure(file) {
  if (typeof file !== 'string' || !file.trim() || file.includes('\0')) return null
  const ran = await run(wt, `../../harness/check-signature ${quote(file)}`, 'Land', true)
  if (ran?.exit !== 0 || ran.output !== ran.json) return null
  const units = parsed(ran)?.units
  if (!Array.isArray(units) || !units.length) return null
  const current = new Set()
  const widths = new Map()
  for (const unit of units) {
    if (!Array.isArray(unit) || ![1, 2].includes(unit.length) ||
        !unit.every(s => typeof s === 'string' && s.trim() && !s.includes('\0'))) return null
    // A command counts alone only when it named no failing detail.
    const [command] = unit
    if (widths.has(command) && widths.get(command) !== unit.length) return null
    widths.set(command, unit.length)
    current.add(JSON.stringify(unit))
  }
  return current.size === units.length ? current : null
}

// harness/failure-origin.md, version 1. Require an exact partition of the redacted signature.
async function failureOrigin(file, signature) {
  const ran = await run('.', `NASHI_CHECK_OUTPUT=${quote(file)} harness/failure-origin ${id}`, 'Land', true)
  if (ran?.exit !== 0 || ran.output !== ran.json) return null
  const answer = parsed(ran)
  const remaining = new Set(signature)
  for (const key of ['item', 'main', 'varying']) {
    if (!Array.isArray(answer?.[key])) return null
    for (const unit of answer[key]) if (!remaining.delete(JSON.stringify(unit))) return null
  }
  if ('unavailable' in answer && (typeof answer.unavailable !== 'string' || !answer.unavailable.trim() ||
      answer.item.length !== signature.size)) return null
  return remaining.size ? null : answer
}

const MAX_FAILED_LANDINGS = 8
const REPEAT = 'This failure repeated. The previous repair changed nothing of this failure. Reconsider the cause before trying again.'
const checks = judgeHistory()
const lints = judgeHistory()
let failedLandings = 0
let conflicts = 0
let lastDirty
let dirtyWarned = false
let reviews = 0
async function reviewItem() {
  phase('Review')
  const review = await agent(`Review the item's diff. Before you answer, write the findings of your answer to ${FINDINGS_FILE}, below the repository root, with the Write tool, as harness/review-findings.md states.\nITEM: ${id}`,
    { agentType: 'nashi-reviewer', schema: REVIEW, phase: 'Review', label: `review ${++reviews}: ${id}` })
  const findings = (review && review.findings) || []
  const must = findings.filter(f => f.mustFix)
  // A finding that names a holdout probe goes to the probe author alone (§7.4); the script checks
  // every finding of the review, so each must-fix one keeps its index there.
  const checked = must.length ? await namingHoldout(findings, 'Review') : { held: [] }
  if (!checked.held) return result('stuck', `the check of the review findings for holdout probe names gave no valid answer: ${checked.reason}`)
  const held = checked.held
  const named = must.flatMap((f, i) => held.includes(findings.indexOf(f)) ? [i] : [])
  let inProbes = must.filter((f, i) => f.where === 'probe' || named.includes(i))
  const inCode = must.filter((f, i) => f.where !== 'probe' && !named.includes(i))
  if (kind === 'fix' && inProbes.some(f => f.where === 'probe')) {
    const state = await carrierAreas('Review')
    if (!state.listed) return result('stuck', `the check of the branch for a carrier's probe findings gave no valid answer: ${state.reason}`)
    const carried = state.sources ? inProbes.filter(f => f.where === 'probe' && areaOf(f) !== null && !state.listed.includes(areaOf(f))) : []
    if (carried.length) {
      // A finding naming a holdout probe reaches the planner by its area alone (§7.4).
      const told = carried.map(f => named.includes(must.indexOf(f))
        ? { area: areaOf(f), namesHoldoutProbe: true }
        : { area: areaOf(f), file: f.file, line: f.line, problem: f.problem })
      const before = (forPlanner && forPlanner.probeFindings) || []
      forPlanner = { ...(forPlanner || { item: id }), probeFindings: [...before, ...told],
        note: 'review findings in probes of areas not in conformance/TARGET_AREAS.txt, which this item changing Sources/ may not answer (ADR-0055 (b) 2); queue a baseline item of each area' }
      inProbes = inProbes.filter(f => !carried.includes(f))
    }
  }
  if (inProbes.length) {
    const ended = await probes(inProbes, 'Review')
    if (ended) return ended
  }
  if (inCode.length) {
    const ended = await implement(`Apply these must-fix review findings and commit. Report under probeFindings any you cannot settle without changing a probe.\n${JSON.stringify(inCode)}`, 'Review')
    if (ended) return ended
  }
}

let retryVarying
for (;;) {
  if (!retryVarying) {
    const ended = await reviewItem()
    if (ended) return ended
  }
  const previousVarying = retryVarying
  retryVarying = null
  phase('Land')
  // harness/preland-lints.md, version 1. Only a clean lint run opens a landing.
  let ran = await run('.', `harness/preland-lints ${id}`, 'Land', true)
  let land = ran && parsed(ran)
  if (!land || ran.output !== ran.json) {
    return result('stuck', `harness/preland-lints gave no valid result: ${ran ? 'exit ' + ran.exit + ': ' + ran.tail.slice(-300) : 'no answer'}`)
  }
  const output = typeof land.output === 'string' && !land.output.includes('\0') && land.output.trim()
  if (land.status === 'error' && ran.exit === 2 && typeof land.reason === 'string' && land.reason.trim()) {
    return result('stuck', `harness/preland-lints: ${land.reason}${output ? ': ' + output : ''}`)
  }
  if (land.status === 'failed' && ran.exit === 1 && output) {
    const signature = await judgeFailure(output)
    if (!signature) return result('stuck', `harness/check-signature gave no valid result for ${output}`)
    const state = lints(signature)
    if (state === 'stuck') return result('stuck', `pre-landing lints repeated three times in a row: ${output}`)
    const ended = await implement(`Lints failed before landing. Read the output below, fix the cause in the item worktree and commit.\n${output}\n${state === 'warn' ? REPEAT : ''}`, 'Land')
    if (ended) return ended
    continue
  }
  if (land.status === 'passed' && ran.exit === 0 && output) {
    ran = await run('.', `harness/land ${id}`, 'Land')
    land = ran && parsed(ran)
    if (!land) return result('stuck', `harness/land gave no result: ${ran ? ran.tail.slice(-300) : 'no answer'}`)
  } else if (ran.exit !== 1 || !['dirty', 'conflict'].includes(land.status) || !validPaths(land)) {
    return result('stuck', `invalid report from harness/preland-lints (exit ${ran.exit})`)
  }
  if (land.status === 'merged') return result('landed', land.commit)
  let task
  if (land.status === 'dirty') {
    // harness/land-result.md, version 1. Never send an incomplete report to a worker.
    if (ran.exit !== 1 || !validPaths(land)) {
      return result('stuck', 'invalid dirty report from harness/land')
    }
    const paths = JSON.stringify(land.paths)
    if (land.protected) return result('stuck', `dirty: protected path among ${paths}`)
    if (args.baseline) return result('stuck', `dirty: baseline item ${paths}`)
    const key = JSON.stringify([...land.paths].sort())
    if (dirtyWarned && key === lastDirty) return result('stuck', `dirty: same paths three times in a row ${paths}`)
    dirtyWarned = key === lastDirty
    lastDirty = key
    task = `Landing found uncommitted changes in ${paths}. Inspect them in the item worktree. Commit work that belongs to the item and drop any unintended changes, leaving the worktree clean.\nGoal of the item: ${goal}`
    if (dirtyWarned) task += '\n' + REPEAT
  } else if (land.status === 'conflict' && land.protected === false) {
    if (++conflicts > 3) return result('conflict-limit', 'four rebase conflicts in one run')
    task = `Landing stopped at a rebase conflict in ${JSON.stringify(land.paths)}. In the item worktree run \`git rebase main\`, resolve the conflict by hand keeping both sides' intent, continue the rebase, check that it builds, and leave the worktree clean.`
  } else if (land.status === 'check-failed') {
    if (ran.exit !== 1) return result('stuck', 'invalid check-failed report from harness/land')
    const signature = await judgeFailure(land.output)
    if (!signature) return result('stuck', 'harness/check-signature gave no valid result for the failed landing')
    const origin = await failureOrigin(land.output, signature)
    if (!origin) return result('stuck', 'harness/failure-origin gave no valid result for the failed landing')
    if (!origin.item.length) {
      if (!origin.main.length && !previousVarying) {
        retryVarying = origin.varying
        continue
      }
      const varying = new Map([...(previousVarying || []), ...origin.varying].map(unit => [JSON.stringify(unit), unit]))
      forPlanner = { ...forPlanner, item: id, failures: { main: origin.main, varying: [...varying.values()] } }
      return result('blocked', origin.main.length ? 'check also failed on main' : 'only varying failures on two consecutive landings')
    }
    const state = checks(new Set(origin.item.map(unit => JSON.stringify(unit))))
    if (state === 'stuck') return result('stuck', 'check-failed: same failure three times in a row')
    if (++failedLandings === MAX_FAILED_LANDINGS) return result('stuck', `${MAX_FAILED_LANDINGS} failed landings, failed differently each time`)
    task = `\`make check\` failed at landing. Its output is ${land.output}; read it for context. Fix only the following item failures in the item worktree and commit.\n${JSON.stringify(origin.item)}
A failure named only by area is of the holdout: fix the behavior the area's memo specifies.`
    if (origin.unavailable) task += `\nharness/failure-origin could not judge (${origin.unavailable}). All failures count as the item's.`
    if (origin.main.length || origin.varying.length) {
      task += `\nThese failures are not yours. Leave them alone.\n${JSON.stringify({ main: origin.main, varying: origin.varying })}`
    }
    if (state === 'warn') task += '\n' + REPEAT
  } else {
    return result('stuck', `${land.status}${land.paths ? ': ' + land.paths.slice(0, 5).join(', ') : ''}`)
  }
  const ended = await implement(task, 'Land')
  if (ended) return ended
}
