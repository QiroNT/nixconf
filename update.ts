#!/usr/bin/env bun

import * as p from '@clack/prompts'
import { $ } from 'bun'
import spawn from 'nano-spawn'
import { ofetch } from 'ofetch'

const FAKE_HASH = 'sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA='

const root = (await $`git rev-parse --show-toplevel`.quiet().text()).trim()
process.chdir(root)
$.cwd(root)

const system = await $`nix eval --impure --raw --expr builtins.currentSystem`.quiet().text()
const flake = `(builtins.getFlake "${root}")`

// File helpers

const read = (file: string) => Bun.file(file).text()

async function replaceIn(file: string, from: string, to: string) {
  const text = await read(file)
  if (!text.includes(from)) throw new Error(`${file}: "${from}" not found`)

  await Bun.write(file, text.replace(from, () => to))
}

function match(text: string, regex: RegExp, what: string) {
  const m = text.match(regex)
  if (!m) throw new Error(`could not find ${what}`)

  return m[1]
}

// Network helpers

const githubRelease = async (repo: string): Promise<string> =>
  (await ofetch(`https://api.github.com/repos/${repo}/releases/latest`)).tag_name

// Go proxy paths escape uppercase letters as "!" + lowercase.
const goLatest = async (module: string): Promise<string> =>
  (await ofetch(`https://proxy.golang.org/${module.replace(/[A-Z]/g, c => `!${c.toLowerCase()}`)}/@latest`)).Version

// Command helpers

// Streams a command's output under `title`, and clears it once the command succeeds.
async function stream(title: string, cmd: string, args: string[], cwd?: string) {
  const tl = p.taskLog({ title })

  try {
    for await (const line of spawn(cmd, args, { cwd }))
      tl.message(line)
  } catch {
    tl.error(`${title} failed`)
    throw new Error(`${title} failed`)
  }

  tl.success(title)
}

// Hash helpers

async function realHash(label: string, expr: string) {
  const s = p.spinner()
  s.start(`fetching ${label}`)
  const out = await $`nix build --no-link --impure --expr ${expr}`.quiet().nothrow()

  const stderr = out.stderr.toString()
  const got = stderr.match(/got:\s+(sha256-[A-Za-z0-9+/=]+)/)
  if (!got) {
    s.error(label)
    throw new Error(`${label}: expected a hash mismatch, nix said:\n${stderr}`)
  }

  s.stop(`${label}: ${got[1]}`)
  return got[1]
}

async function refreshHash(label: string, file: string, hash: string, expr: string) {
  await replaceIn(file, hash, FAKE_HASH)

  try {
    await replaceIn(file, FAKE_HASH, await realHash(label, expr))
  } catch (e) {
    await replaceIn(file, FAKE_HASH, hash)
    throw e
  }
}

// Steps

const steps: Record<string, () => Promise<unknown>> = {
  async flake() {
    await stream('nix flake update', 'nix', ['flake', 'update'])
  },

  async cargo() {
    await stream('cargo upgrade', 'cargo', ['upgrade'], 'packages/helix-chinos')
    await stream('cargo update', 'cargo', ['update'], 'packages/helix-chinos')
  },

  async certdx() {
    const file = 'packages/certdx/package.nix'
    const text = await read(file)

    const current = match(text, /version = "(.+?)";/, 'certdx version')
    const latest = (await githubRelease('ParaParty/certdx')).replace(/^v/, '')
    if (current === latest) return p.log.info(`${current} is up to date`)

    p.log.info(`${current} -> ${latest}`)
    await replaceIn(file, `version = "${current}"`, `version = "${latest}"`)

    const pkg = (name: string) => `${flake}.packages."${system}".certdx-${name}`

    const srcHash = match(text, /sha256 = "(.+?)";/, 'certdx src hash')
    await refreshHash('src', file, srcHash, `${pkg('client')}.src`)

    for (const [, name, hash] of text.matchAll(/(\w+) = buildExec "\w+" "(.+?)";/g)) {
      await refreshHash(`${name} vendorHash`, file, hash, `${pkg(name)}.goModules`)
    }
  },

  async caddy() {
    const file = 'modules/hosts/chinos-hlb24/_nixos/caddy.nix'
    const text = await read(file)

    const pluginList = match(text, /plugins = \[([^\]]*)\];/, 'caddy plugins')
    const plugins: string[] = []
    for (const [, module, current] of pluginList.matchAll(/"([^"@]+)@([^"]+)"/g)) {
      const latest = await goLatest(module)
      if (latest !== current) {
        p.log.info(`${module} ${current} -> ${latest}`)
        await replaceIn(file, `"${module}@${current}"`, `"${module}@${latest}"`)
      }

      plugins.push(`${module}@${latest}`)
    }

    const hash = match(text, /hash = "(.+?)";/, 'caddy hash')
    const got = await realHash(
      'caddy with plugins',
      `(${flake}.inputs.nixpkgs.legacyPackages."${system}".caddy.withPlugins {
        plugins = [ ${plugins.map(p => JSON.stringify(p)).join(' ')} ];
        hash = "${FAKE_HASH}";
      }).src`,
    )
    await replaceIn(file, hash, got)
  },

  async 'forgejo-runner'() {
    const file = 'modules/hosts/chinos-hlb24/_nixos/docker/docker-compose.yml'
    const text = await read(file)

    const current = Number(match(text, /code\.forgejo\.org\/forgejo\/runner:(\d+)\s*$/m, 'forgejo-runner major'))
    const registry = 'https://code.forgejo.org/v2'
    const { token } = await ofetch(`${registry}/token`)
    const majors: number[] = []
    let last: string | undefined
    do {
      const { tags } = await ofetch<{ tags: string[] }>(`${registry}/forgejo/runner/tags/list`, {
        headers: { Authorization: `Bearer ${token}` },
        query: { last },
      })
      majors.push(...tags.filter(tag => /^\d+$/.test(tag)).map(Number))
      last = tags.at(-1)
    } while (last)

    if (!majors.length) throw new Error('could not find forgejo-runner major tags')
    const newer = majors.filter(major => major > current).sort((a, b) => a - b)
    if (!newer.length) return p.log.info(`major ${current} is up to date`)

    p.log.warn(`forgejo-runner major ${current} -> ${newer.join(', ')} available. Review and update ${file} manually.`)
  },

  async satisfactory() {
    const file = 'vendor/satisfactory-server-flake/pkgs/satisfactory-server/default.nix'
    const text = await read(file)

    const appId = match(text, /appId = "(\d+)";/, 'appId')
    const depotId = match(text, /depotId = "(\d+)";/, 'depotId')
    const current = match(text, /manifestId = "(\d+)";/, 'manifestId')

    const { depots } = (await ofetch(`https://api.steamcmd.net/v1/info/${appId}`)).data[appId]
    const latest = depots[depotId].manifests.public.gid
    if (current === latest) return p.log.info(`manifest ${current} is up to date`)

    const version = match(text, /version = "(\d+)";/, 'version')
    const build = depots.branches.public.buildid
    p.log.info(`build ${version} -> ${build}, manifest ${current} -> ${latest}`)
    await replaceIn(file, `version = "${version}"`, `version = "${build}"`)
    await replaceIn(file, `manifestId = "${current}"`, `manifestId = "${latest}"`)

    const hash = match(text, /hash = "(.+?)";/, 'satisfactory hash')
    const expr = `${flake}.inputs.satisfactory-server-flake.packages.x86_64-linux.satisfactory-server-unwrapped.src`
    await refreshHash('depot', file, hash, expr)
  },
}

// Main

p.intro('update')

let selected = Bun.argv.slice(2)
if (!selected.length && process.stdin.isTTY) {
  const picked = await p.multiselect({
    message: 'Steps to run',
    options: Object.keys(steps).map(value => ({ value })),
    initialValues: Object.keys(steps),
  })
  if (p.isCancel(picked)) {
    p.cancel('cancelled')
    process.exit(130)
  }

  selected = picked
}
if (!selected.length) selected = Object.keys(steps)

const unknown = selected.filter(name => !(name in steps))
if (unknown.length) {
  p.cancel(`unknown steps: ${unknown.join(', ')}; available: ${Object.keys(steps).join(', ')}`)
  process.exit(2)
}

const failed: string[] = []
for (const name of Object.keys(steps).filter(name => selected.includes(name))) {
  p.log.step(name)

  try {
    await steps[name]()
  } catch (e) {
    failed.push(name)
    p.log.error((e as Error).message)
  }
}

p.note((await $`git diff --stat`.quiet().text()).trimEnd() || 'no changes', 'git diff --stat')

if (failed.length) {
  p.cancel(`failed: ${failed.join(', ')}`)
  process.exit(1)
}
p.outro('done')
