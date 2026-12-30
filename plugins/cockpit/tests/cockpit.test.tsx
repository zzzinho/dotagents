import type { On, SessionUsage } from 'claude-code'
import { expect, mock, test } from 'claude-code/testing'

const NOW = Date.UTC(2026, 0, 1, 12)
const PROPS = { text: null, isManaged: false, isWorking: false, maxRows: 5, columns: 200 }
const USAGE: SessionUsage = {
  startedAt: 0,
  context: { tokens: 108_000, window: 200_000, percent: 54 },
  rateLimits: [
    { kind: 'five_hour', percentUsed: 81.2, resetsAt: new Date(NOW).toISOString() },
    { kind: 'seven_day', percentUsed: 60, resetsAt: new Date(NOW).toISOString() },
  ],
  cost: { usd: 7.149 },
  promptCache: { isWarm: true, ttl: '1h', expiresAt: NOW, lastMissCauses: ['tools_changed'] },
}

type Commands = { resources: string | null; git: string | null }

/** Stands for the engine. `null` output is a command that fails. */
function engine(on: On, usage: SessionUsage, commands: Commands, record?: object) {
  const runs: string[] = []
  const clock = mock.clock(on, { now: NOW })
  mock.env(on, { HOME: '/home/me' })
  on('session.id', () => ({ value: '0123456789ab' }))
  on('session.model', () => ({ value: 'claude-opus-5-6' }))
  on('session.cwd', () => ({ value: '/home/me/code' }))
  on('session.surfaces', () => ({ value: ['terminal'] }))
  on('session.usage', () => ({ value: usage }))
  on('session.start', (_, e) => ({ cwd: e.cwd }))
  on('turn.complete', (_, e) => ({ text: e.answer }))
  on('fs.read', (_, e) => {
    if (!record || e.path !== '/home/me/.claude/sessions/4242.json') throw new Error(`no ${e.path}`)
    return { value: JSON.stringify(record) }
  })
  on('process.run', async (_, e) => {
    const name = e.argv[0] === 'git' ? 'git' : 'resources'
    runs.push(name)
    await clock.sleep(1000)
    const stdout = commands[name]
    return {
      value: {
        exitCode: stdout === null ? 1 : 0,
        stdout: stdout ?? '',
        stderr: '',
        isStdoutTruncated: false,
        isStderrTruncated: false,
      },
    }
  })
  return { clock, runs }
}

const START = { cwd: '/', surface: 'terminal', isInteractive: true } as const
const TURN = { answer: '', durationMs: 1, isAborted: false, turnId: 't', reason: 'answer' } as const
const SITE = { plugin: 'cockpit', surface: 'terminal', component: 'StatusLine' } as const
const FULL = { resources: '1.50 2.00 4242\n', git: '## main...origin/main\n M a\n' }
const EMPTY: SessionUsage = { startedAt: 0, context: { window: 200_000 }, rateLimits: [] }

const rows = [
  {
    name: 'every figure the engine and the commands have',
    usage: USAGE,
    commands: FULL,
    maxRows: 5,
    lines: [
      /^01234567 {2}🤖 Opus 5\.6 {2}━{20} 54% {2}~\/code {2}🌿 main\*$/,
      /^🪫 5h ━{12} 81% →\d\d:\d\d {2}7d ━{12} 60% →[A-Z][a-z]{2} \d\d:\d\d {2}Cost \$7\.15$/,
      /^🧊 Cache warm 1h →\d\d:\d\d {2}Miss \(tools_changed\) {2}💻 CPU 1\.5c RAM 2\.0G$/,
    ],
  },
  {
    name: 'fire from four cores',
    usage: EMPTY,
    commands: { resources: '4.00 0.04 4242\n', git: '## No commits yet on dev\n' },
    maxRows: 5,
    lines: [/🌿 dev$/, /^🔥 CPU 4\.0c RAM 0\.0G$/],
  },
  {
    name: 'a failed command or a detached HEAD leaves its item out',
    usage: EMPTY,
    commands: { resources: null, git: '## HEAD (no branch)\n' },
    maxRows: 5,
    lines: [/~\/code$/],
  },
  { name: 'no more rows than the engine gives', usage: USAGE, commands: FULL, maxRows: 1, lines: [/^01234567/] },
]

for (const row of rows) {
  test(row.name, async ($, on) => {
    const { clock } = engine(on, row.usage, row.commands)
    await $.session.start(START)
    await clock.advance(2000)

    const ui = await $.ui.mount({ ...SITE, props: { ...PROPS, maxRows: row.maxRows } })
    const box = await ui.find({ type: 'Box' })
    const lines = (box?.children ?? []) as { text: string }[]

    expect(lines).toHaveLength(row.lines.length)
    for (const [i, line] of row.lines.entries()) {
      expect(await ui.find({ type: 'Text', text: line }), `line ${i + 1}: ${box?.text}`).toBeDefined()
    }
    await ui.unmount()
  })
}

const names = [
  { name: 'the name the person gave', record: { sessionId: '0123456789ab', name: 'dot', nameSource: 'user' }, shown: /^dot {2}/ },
  { name: 'the ID when the engine made the name up', record: { sessionId: '0123456789ab', name: 'x', nameSource: 'auto' }, shown: /^01234567 {2}/ },
  { name: 'the ID when the record is of another session', record: { sessionId: 'other', name: 'x', nameSource: 'user' }, shown: /^01234567 {2}/ },
  { name: 'the ID without a record', record: undefined, shown: /^01234567 {2}/ },
]

for (const row of names) {
  test(`loaded in a running session, it shows ${row.name}`, async ($, on) => {
    const { clock } = engine(on, EMPTY, FULL, row.record)
    await $.session.start(START)
    await clock.advance(3000)

    const ui = await $.ui.mount({ ...SITE, props: PROPS })
    expect(await ui.find({ type: 'Text', text: row.shown })).toBeDefined()
    await ui.unmount()
  })
}

test('effort and hit ratio arrive with the session’s turns, a subagent’s left out', async ($, on) => {
  engine(on, EMPTY, FULL)
  on('turn.step', async function* (_, e) {
    return { turnId: e.turnId, index: e.index, answer: '', toolUses: [], stopReason: 'end_turn', usage: null }
  })
  const usage = {
    input_tokens: 10,
    output_tokens: 1,
    cache_read_input_tokens: 90,
    cache_creation_input_tokens: 0,
    model: 'm',
  }
  await $.session.start(START)
  for (const [agentId, effort] of [[undefined, 'high'], ['a1', 'low']] as const) {
    const agent = agentId === undefined ? {} : { agentId }
    for await (const _ of $.turn.step({ turnId: 't', index: 0, model: 'm', messageCount: 1, effort, ...agent }));
  }
  await $.turn.complete({ ...TURN, usage })
  await $.turn.complete({ ...TURN, agentId: 'a1', usage: { ...usage, cache_read_input_tokens: 0 } })

  const ui = await $.ui.mount({ ...SITE, props: PROPS })
  expect(await ui.find({ type: 'Text', text: /🤖 Opus 5\.6 high / })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: /^Hit 90%/ })).toBeDefined()
  await ui.unmount()
})

test('commands run at start, every 30 s and when a turn ends, one at a time', async ($, on) => {
  const { clock, runs } = engine(on, EMPTY, FULL)
  await $.session.start(START)
  await $.turn.complete(TURN) // the first run is still under way
  await clock.advance(5000)
  expect(runs).toEqual(['resources', 'git'])

  await clock.advance(25_000)
  await clock.advance(5000)
  expect(runs).toHaveLength(4)

  await $.turn.complete(TURN)
  await clock.advance(5000)
  expect(runs).toHaveLength(6)
})
