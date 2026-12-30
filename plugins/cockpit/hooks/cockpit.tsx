import { atom, read, update } from 'claude-code'
import type { EngineInterface, Register, RenderElement } from 'claude-code'

import type { CockpitStatus } from '../types'

const NO_INPUT = { cached: 0, total: 0 }
const status = atom(
  { plugin: 'cockpit', key: 'status' } as const,
  {
    id: '',
    name: null,
    model: '',
    effort: null,
    cwd: '',
    home: null,
    usage: null,
    input: NO_INPUT,
    git: null,
    resources: null,
  },
  { shape: 'status-1' },
)

const put = ($: EngineInterface, patch: Partial<CockpitStatus>) =>
  update($, status, now => ({ ...now, ...patch }))

async function refreshSession($: EngineInterface) {
  const [id, model, cwd, usage] = await Promise.all([
    $.session.id(),
    $.session.model(),
    $.session.cwd(),
    $.session.usage(),
  ])
  await put($, { id, model, cwd, usage })
}

async function run($: EngineInterface, argv: string[]) {
  try {
    const { exitCode, stdout } = await $.process.run(argv)
    return exitCode === 0 ? stdout : ''
  } catch {
    return ''
  }
}

function parseGit(stdout: string): CockpitStatus['git'] {
  const [head = '', ...changes] = stdout.trimEnd().split('\n')
  const branch = /^## (?:No commits yet on )?(\S+?)(?:\.\.\.\S+)?(?: \[.*\])?$/.exec(head)?.[1]
  return branch === undefined ? null : { branch, isDirty: changes.length > 0 }
}

function parseResources(stdout: string) {
  const match = /^([\d.]+) ([\d.]+) (\d+)$/.exec(stdout.trim())
  return match && { cores: Number(match[1]), gb: Number(match[2]), pid: Number(match[3]) }
}

// No API gives the session's name, and hooks carry it only at session start: a mod
// loaded later reads the engine's own record. Undefined when that has no answer.
async function readName($: EngineInterface, pid: number, id: string): Promise<string | null | undefined> {
  try {
    const dir = (await $.env.get('CLAUDE_CONFIG_DIR')) ?? `${await $.env.get('HOME')}/.claude`
    const session = JSON.parse(await $.fs.read(`${dir}/sessions/${pid}.json`))
    if (session.sessionId !== id) return undefined
    return typeof session.name === 'string' && session.nameSource !== 'auto' ? session.name : null
  } catch {
    return undefined
  }
}

let isRefreshing = false

// One child at a time, so git is never counted as the session's own work.
async function refreshProcesses($: EngineInterface) {
  if (isRefreshing) return
  isRefreshing = true
  try {
    const script = `${$.plugin.root}/scripts/resources.sh`
    const id = await $.session.id()
    const resources = parseResources(await run($, ['sh', script, id]))
    const name = resources ? await readName($, resources.pid, id) : undefined
    const git = parseGit(
      await run($, ['git', '--no-optional-locks', 'status', '--porcelain', '--branch', '--no-ahead-behind']),
    )
    await put($, { resources: resources && { cores: resources.cores, gb: resources.gb }, git, ...(name !== undefined && { name }) })
  } finally {
    isRefreshing = false
  }
}

// claude-opus-5-6 → Opus 5.6. Any other form is shown as it is.
function modelLabel(model: string) {
  const match = /^claude-([a-z]+)-(\d{1,2})(?:-(\d{1,2}))?(?![\d])/.exec(model)
  if (!match) return model
  const [, family = '', major, minor] = match
  return `${family[0]?.toUpperCase()}${family.slice(1)} ${major}${minor ? `.${minor}` : ''}`
}

const level = (value: number, warn: number, alarm: number) =>
  value > alarm ? 'red' : value > warn ? 'yellow' : 'green'

const two = (n: number) => String(n).padStart(2, '0')
const clock = (at: Date) => `${two(at.getHours())}:${two(at.getMinutes())}`
const DAYS = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']

function shortPath(cwd: string, home: string | null) {
  const isUnderHome = home && (cwd === home || cwd.startsWith(`${home}/`))
  return isUnderHome ? `~${cwd.slice(home.length)}` : cwd
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    if (e.surface === 'terminal') {
      await put($, { home: (await $.env.get('HOME')) ?? null })
      await refreshSession($)
      void refreshProcesses($)
      $.clock.every(30_000, () => {
        void refreshSession($)
        void refreshProcesses($)
      })
    }
    return next(e)
  })

  on('classic.SessionStart', async ($, e, next) => {
    await put($, { name: e.session_title ?? null })
    if (e.source !== 'compact') await put($, { input: NO_INPUT })
    await refreshSession($)
    return next(e)
  })

  // Only the first request of a turn: a hook here is handed every chunk of the response.
  on('turn.step', { index: 0 }, async function* ($, e, next) {
    if (e.agentId === undefined) void put($, { effort: e.effort === undefined ? null : String(e.effort) })
    return yield* next(e)
  })

  on('session.measure', async ($, e, next) => {
    await refreshSession($)
    return next(e)
  })

  on('turn.complete', async ($, e, next) => {
    if (e.agentId === undefined) {
      const { usage } = e
      if (usage) {
        const cached = usage.cache_read_input_tokens
        const total = cached + usage.cache_creation_input_tokens + usage.input_tokens
        await update($, status, now => ({
          ...now,
          input: { cached: now.input.cached + cached, total: now.input.total + total },
        }))
      }
      if ((await $.session.surfaces()).includes('terminal')) void refreshProcesses($)
    }
    return next(e)
  })

  on('ui.render', { component: 'StatusLine' }, async ($, e) => {
    const { Box, Text } = $.ui.resolve(e)
    const { id, name, model, effort, cwd, home, usage, input, git, resources } = await read($, status)

    const bar = (percent: number, width: number, color: string) => {
      const filled = Math.min(width, Math.floor((percent * width) / 100))
      return (
        <Text>
          <Text color={color}>{'━'.repeat(filled)}</Text>
          <Text dimColor>{'━'.repeat(width - filled)}</Text>
        </Text>
      )
    }

    const limit = (kind: string, label: string, when: (at: Date) => string) => {
      const found = usage?.rateLimits.find(one => one.kind === kind)
      if (!found) return null
      const percent = Math.round(found.percentUsed)
      const color = level(percent, 50, 80)
      return (
        <Text>
          <Text color="cyan">{label}</Text> {bar(percent, 12, color)} <Text color={color}>{percent}%</Text>
          {found.resetsAt && <Text dimColor> →{when(new Date(found.resetsAt))}</Text>}
        </Text>
      )
    }

    const percent = usage?.context.percent
    const fiveHour = limit('five_hour', '5h', clock)
    const fiveHourUsed = usage?.rateLimits.find(one => one.kind === 'five_hour')?.percentUsed ?? 0
    const cache = usage?.promptCache
    const hit = input.total > 0 ? Math.floor((input.cached / input.total) * 100) : null

    const lines: (RenderElement | null | undefined | false | '')[][] = [
      [
        (name ?? id) && (
          <Text color="cyan" bold>
            {name ?? id.slice(0, 8)}
          </Text>
        ),
        model && (
          <Text>
            🤖{' '}
            <Text color="magenta" bold>
              {modelLabel(model)}
            </Text>
            {effort && <Text color="yellow"> {effort}</Text>}
          </Text>
        ),
        percent !== undefined && (
          <Text>
            {bar(percent, 20, level(percent, 50, 80))} <Text dimColor>{percent}%</Text>
          </Text>
        ),
        cwd && <Text color="yellow">{shortPath(cwd, home)}</Text>,
        git && (
          <Text>
            🌿{' '}
            <Text color="green">
              {git.branch}
              {git.isDirty && '*'}
            </Text>
          </Text>
        ),
      ],
      [
        fiveHour && (
          <Text>
            {Math.round(fiveHourUsed) > 80 ? '🪫' : '🔋'} {fiveHour}
          </Text>
        ),
        limit('seven_day', '7d', at => `${DAYS[at.getDay()]} ${clock(at)}`),
        usage?.cost && (
          <Text>
            <Text color="cyan">Cost</Text> <Text color="yellow">${usage.cost.usd.toFixed(2)}</Text>
          </Text>
        ),
      ],
      [
        cache && (
          <Text>
            🧊 <Text color="cyan">Cache</Text>{' '}
            {cache.isWarm ? <Text color="green">warm</Text> : <Text color="yellow">cold</Text>}
            {cache.isWarm && <Text dimColor> {cache.ttl}</Text>}
            {cache.isWarm && cache.expiresAt && <Text dimColor> →{clock(new Date(cache.expiresAt))}</Text>}
          </Text>
        ),
        hit !== null && (
          <Text>
            <Text color="cyan">Hit</Text>{' '}
            <Text color={hit >= 80 ? 'green' : hit >= 50 ? 'yellow' : 'red'}>{hit}%</Text>
          </Text>
        ),
        cache?.lastMissCauses && (
          <Text>
            <Text color="cyan">Miss</Text> <Text dimColor>({cache.lastMissCauses.join(',')})</Text>
          </Text>
        ),
        resources && (
          <Text>
            {resources.cores >= 4 ? '🔥' : '💻'} <Text color="cyan">CPU</Text>{' '}
            <Text color={resources.cores >= 4 ? 'red' : resources.cores >= 1 ? 'yellow' : 'green'}>
              {resources.cores.toFixed(1)}c
            </Text>{' '}
            <Text color="cyan">RAM</Text> <Text dimColor>{resources.gb.toFixed(1)}G</Text>
          </Text>
        ),
      ],
    ]

    // Where managed settings own the status line the engine draws theirs above these rows.
    return (
      <Box flexDirection="column">
        {lines
          .map(items => items.filter(item => !!item))
          .filter(items => items.length > 0)
          .slice(0, e.props.maxRows)
          .map(items => (
            <Text wrap="truncate-end">{items.flatMap((item, i) => (i > 0 ? ['  ', item] : [item]))}</Text>
          ))}
      </Box>
    )
  })
}
