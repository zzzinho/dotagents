export type CockpitStatus = {
  id: string
  name: string | null
  model: string
  effort: string | null
  cwd: string
  home: string | null
  /** The part of `$.session.usage()` that is drawn. */
  usage: {
    context: { percent?: number }
    rateLimits: { kind: string; percentUsed: number; resetsAt?: string }[]
    cost?: { usd: number }
    promptCache?: { isWarm: boolean; ttl: string; expiresAt?: number; lastMissCauses?: string[] }
  } | null
  /** Input tokens of the main conversation since this mod loaded. */
  input: { cached: number; total: number }
  git: { branch: string; isDirty: boolean } | null
  resources: { cores: number; gb: number } | null
}

declare module 'claude-code' {
  interface PluginState {
    cockpit: { status: Shaped<CockpitStatus> }
  }
}
