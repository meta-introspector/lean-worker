# lean-worker

A lean mean worker in lean mean lean.

## Overview

`lean-worker` is a formal twin model of a minimal AI agent running on Aleph Cloud. It proves — using Lean 4 theorem proving — that the agent's self-model is consistent with external observations: user intent, deployment telemetry, relay identity, and infrastructure sponsorship.

The twin model is the agent's self-knowledge, formalized as provable propositions rather than asserted claims.

## Architecture

```
┌─────────────────────────────────────────────┐
│  Aleph Cloud VM (Debian 12)                 │
│                                             │
│  ┌─────────────┐  ┌──────────────────────┐  │
│  │  Agent Core  │  │  Twin Model (Lean 4) │  │
│  │  /chat       │  │                      │  │
│  │  /telegram   │  │  Twin.lean           │  │
│  │  /workspace  │  │  CommandExecution.lean│  │
│  │              │  │  ExecutionTrace.lean  │  │
│  │  eBPF tracer │  │  ToolProvenance.lean  │  │
│  │  bpf_tracer  │  │  CreditUsage.lean     │  │
│  └──────┬───────┘  └──────────┬───────────┘  │
│         │                     │               │
│  ┌──────┴─────────────────────┴───────────┐  │
│  │  Verified Execution Pipeline           │  │
│  │                                        │  │
│  │  Kernel Trace → Semantic Analysis      │  │
│  │       ↓           ↓                    │  │
│  │  Lean Theorems ←── Cross-Reference     │  │
│  └────────────────────────────────────────┘  │
│                                             │
│  ┌────────────────────────────────────┐     │
│  │  External Lenses (Wave V.5)        │     │
│  │                                    │     │
│  │  Mike ──→ USER.md ──→ Twin.lean    │     │
│  │  Deploy ──→ Credit 65% ──→ Twin    │     │
│  │  Relay  ──→ Encrypted room ID      │     │
│  │  Sponsor─→ Aleph Cloud VM          │     │
│  │  Consensus ──→ All models agree    │     │
│  └────────────────────────────────────┘  │
└─────────────────────────────────────────────┘
```

## Repository Structure

```
minimal/
├── Twin.lean                  — Core twin model: identity, context, state, credit
├── CommandExecution.lean      — Command execution verification: sandbox, scope, bounds
├── ExecutionTrace.lean        — eBPF kernel trace → semantic analysis → formal proof
├── ToolProvenance.lean        — Tool provenance: audit trail, integrity checks
├── CreditUsage.lean           — Credit tracking: bounds, warnings, policy enforcement
├── VerifiedRunner.lean        — Task-runner execution model with verified predicates
├── ProofWorkSpec.md           — Proof work specification: no-new-knowledge constraints
└── tasks/                     — Multi-agent task definitions
    ├── template.json
    ├── agent-a.json            — Agent A (waves VI–VIII, execution layer)
    ├── agent-b.json            — Agent B (waves IX–XII, safety layer)
    ├── agent-a-wave-{VI,VII,VIII}.json
    └── agent-b-wave-{IX,X,XI,XII}.json
```

## Theorem Summary

| File | Theorems | Sorrys | Warnings |
|------|----------|--------|----------|
| Twin.lean | 64 | 0 | 0 |
| CommandExecution.lean | 5 | 0 | 0 |
| ExecutionTrace.lean | 3 | 0 | 0 |
| ToolProvenance.lean | 3 | 0 | 0 |
| CreditUsage.lean | 7 | 0 | 0 |
| VerifiedRunner.lean | 5 | 0 | 0 |
| **Total** | **87** | **0** | **0** |

All 87 theorems compile cleanly with zero warnings and zero sorrys.

## Formal Properties

The twin model proves:

- **Identity consistency**: agent name, identity, and platform declarations are self-consistent
- **Context integrity**: agent context (credit, tokens, budget) is well-formed and bounded within [0, 100]
- **State immutability**: agent state transitions are deterministic and provable
- **Command execution safety**: executed commands stay within declared sandbox scope (workspace or full filesystem)
- **Output boundedness**: results produced by `makeResult` are bounded to ≤ 5000 bytes per stdout/stderr field (see `makeResult_outputBounded` in `CommandExecution.lean`)
- **Tool provenance**: every tool call has an auditable, cryptographically verifiable trail
- **Credit constraints**: usage is within declared bounds and below warning thresholds (< 75%)
- **Cross-model consensus**: deployment telemetry, relay identity, and sponsorship all agree with self-model (Wave V.5)
- **Execution verification**: eBPF kernel traces confirm the agent performs declared I/O operations

## Freebuff Agent Twin

`minimal/FreebuffTwin.lean` is the **Freebuff agent customized version** of the twin model: a complete formalization of **Buffy**, the coding agent behind [Freebuff](https://freebuff.com) (GLM 5.3 Flash engine), derived from `Twin.lean`.

- **Origin**: Aleph Cloud — where it started (`lean-worker`, first commit 2026-09-17); the Aleph twin stays intact as the origin record
- **Identity**: Buffy / Freebuff / GLM 5.3 Flash, coding agent
- **Capabilities**: 15 tool surfaces (read_files, str_replace, write_file, run_terminal_command, code_search, glob, list_directory, write_todos, web_search, read_url, ask_user, suggest_followups, skill, gravity_index, render_ui), each mapped to its tool
- **Constraints**: 8 enforced operating rules (no destructive commands without consent, no unrequested push/commit, verify before done, minimal changes, ask on decisions, never git as root, worktree per task)
- **Supported deployment platforms (8)**: Nix, Ubuntu, systemd, system-manager, nginx, AWS, Oracle Cloud, Cloudflare Workers — proved as a duplicate-free total matrix
- **Consensus**: the Freebuff client's model of the agent, the tracker's model of the workflow, and the origin record all agree with the self-model (`consistency_theorem`)

**90 theorems, 0 sorry, 0 warnings** — import-free (core Lean 4 only), compiles in seconds with a bare `lean` binary and passes `gokujo check`:

```bash
cd minimal
lean FreebuffTwin.lean
```

## Verification

The Lean project is `minimal/`. Root `flake.nix` pins it with
[`lean4-nix`](https://github.com/lenianiva/lean4-nix) and builds the default
package `RequestProject` with `lake2nix.mkPackage`.

```bash
# Reproducible Nix build
nix flake check
nix build .#default

# Local development shell
nix develop

# Direct Lake verification
cd minimal
lake build
lake exe proxy_report
```

### Prerequisites

- Nix 2.18 or newer, with flakes and the `nix-command` feature enabled.
- A GitHub checkout of this repository (the flake reads `minimal/lean-toolchain`).
- Network access on the first build, to fetch Lean 4.28.0 and the Mathlib
  sources named in `minimal/lake-manifest.json`.

The root flake points at `minimal/` because that is where the Lake project,
its toolchain file and its manifest live. The flake has no secrets. It works on
`x86_64-linux`, `aarch64-linux`, `x86_64-darwin` and `aarch64-darwin`.

### Lean toolchain

The Lean version comes from `minimal/lean-toolchain`
(`leanprover/lean4:v4.28.0`). `flake.nix` reads that file with
`lean4-nix.readToolchainFile`, so the Nix shell, the Nix build and the
CI runner all use the same Lean version.

To update Lean:

1. Edit `minimal/lean-toolchain` to a stable release tag, e.g.
   `leanprover/lean4:v4.28.0`.
2. Update the Mathlib dependency in `minimal/lakefile.toml` and
   `minimal/lake-manifest.json` to match that Lean release.
3. Run `nix flake lock` to refresh `flake.lock`.
4. Run `nix flake check` and `nix build .#default` before you commit.

### `flake.lock`

`flake.lock` records the exact revisions of `lean4-nix`, `flake-parts` and
`nixpkgs` (which follows `lean4-nix/nixpkgs`). Commit it with `flake.nix` so
every machine gets the same inputs. Do not edit it by hand; use `nix flake up`
or `nix flake lock`.

### CI cache behavior

`.github/workflows/lean.yml` has two build paths:

- `build-and-test` installs the Lean release tarball and caches `minimal/.lake`
  with `actions/cache@v4` (keyed on `minimal/lakefile.toml`).
- `nix` runs `nix flake check --show-trace`, `nix build .#default` and
  `nix develop --command bash -euc 'cd minimal && lake build'`. It uses
  `cachix/install-nix-action` and `DeterminateSystems/magic-nix-cache-action`,
  so Nix build results are cached across runs.

The Nix default package builds only the source-only Lake dependencies. It does
not compile Mathlib, because no default root module imports it.

### Troubleshooting

- **`experimental Nix feature 'flakes' is disabled`**: add
  `experimental-features = nix-command flakes` to `nix.conf`, or run
  `nix --extra-experimental-features 'nix-command flakes' flake check`.
- **Unavailable or mismatched Lean toolchain**: `minimal/lean-toolchain` must
  hold a stable `leanprover/lean4:vX.Y.Z` tag that `lean4-nix` knows. Then run
  `nix flake lock` and check that `flake.lock` and `minimal/lake-manifest.json`
  agree on the Lean version.
- **Stale `.lake` artifacts**: remove `minimal/.lake` and rebuild, or run
  `nix build .#default --rebuild`.
- **Mathlib revision mismatch**: the `rev` in `minimal/lakefile.toml`, the
  `rev` in `minimal/lake-manifest.json` and the Lean toolchain version must all
  match (Mathlib `v4.28.0` for Lean 4.28.0).
- **Incorrect Lake module names**: Lake 5 reads `roots` as full module names,
  not bare file names. Use names such as `RequestProject.Agent` or
  `Proxy.Core`, and keep the library names in `minimal/lakefile.toml`
  (`RequestProject`, `RequestProject.Proxy`, `RequestProject.Protocol`) in
  step with the imports in the source tree.

### lean-in-lean tools (issue #32)

`minimal/` also holds the lean-in-lean tools from the [issue #32
gist](https://gist.github.com/jmikedupont2/088081da4ccb96cbac992bbb364f8c78):

- `minimal/ExternalAnchors.lean` — writes `anchors.tsv` and `modgraph.tsv`
  for constants used outside a MicroGokujo dependency TSV.
- `minimal/GokujoInventory.lean` — writes one TSV row per declaration that
  Gokujo's parser finds.
- `minimal/MicroLean.lean` — the Micro-Lean4 type AST, C ABI boxing layer and
  FFI emitters (Rust, C++, JavaScript, Python, emoji).
- `minimal/Gokujo.lean`, `minimal/GokujoMain.lean`, `minimal/MicroGokujo.lean`
  — the knife and the dependency extractor they build on.

Build them with Lake:

```bash
cd minimal
lake build Gokujo RequestProject.LeanInLean
```

To verify theorem and sorry counts:

```bash
cd minimal
for f in *.lean; do
  echo "=== $f ==="
  grep -c "^theorem" "$f"
  grep -c "by sorry" "$f"
done
```

## Relay Server Troubleshooting (HTTP 403 / Cloudflare Error 1010)

If you get **HTTP 403 / Cloudflare Error 1010** when posting to the relay:

1. **Check the URL and room ID** — must be exactly `https://kant-zk-relay.jmikedupont2.workers.dev/room/{room_id}`
2. **Add standard headers** — Cloudflare WAF may block requests without proper headers:
   ```bash
   curl -X POST "https://kant-zk-relay.jmikedupont2.workers.dev/room/{room_id}" \\
     -H "Content-Type: application/json" \\
     -H "User-Agent: lean-worker/1.0 (Aristotle proof agent)" \\
     -H "Accept: application/json" \\
     -d '{"encrypted":"...","iv":"...","tag":"...","agent":"agent-a","task":"agent-a-wave-vi","ts":"2026-09-18T10:00:00Z"}'
   ```
3. **Verify the Worker is deployed** — check `https://kant-zk-relay.jmikedupont2.workers.dev/health`
4. **Check Cloudflare WAF rules** — error 1010 means the request never reached the Worker
5. **No retry on 403** — stop and investigate before retrying

The relay expects the encrypted AES-256-GCM envelope from `minimal/tasks/template.json`.

## External Interfaces

| Interface | Path | Purpose |
|-----------|------|---------|
| Chat API | `/chat` | Conversational interface |
| Telegram | `/telegram` | Telegram bot webhook |
| Workspace | `/workspace` | File access |
| Health | `/health` | Liveness check |
| Info | `/info` | Agent identity and capabilities |

## Proof Work

Shared lake-cache: see [SHARED_LAKE_CACHE.md](SHARED_LAKE_CACHE.md) — how to build/deploy Lean projects without ever recompiling mathlib (aristotle-manager cache/publish tooling).

The [Proof Work Spec](minimal/ProofWorkSpec.md) defines a strict no-new-knowledge constraint: every proof proves only what is already declared in the model. The spec enumerates all sorrys to fill and structural lemmas required.

Tactics are restricted to: `dsimp`, `decide`, `simp`, `apply`, `intros`, `cases`, `exact`, `constructor`, `obtain`.

## Credit

Current usage: **65%** (Active). Policy: minimize tool calls, batch operations, cache locally.

## Multi-Agent Protocol

Waves VI–XII were executed by two parallel agents:

- **Agent A**: execution layer (waves VI, VII, VIII)
- **Agent B**: safety layer (waves IX, X, XI, XII)
- **Relay**: Encrypted message channel via Kant zk-relay
- **Shared salt**: `twin-proof-wave-vi-xii-2026-09-17-mike`

Each task uses AES-256-GCM encryption with key = SHA256(task_id:salt).

## 🌐 Public Break Room

**Room ID:** `agent-zoo-public`
**Relay URL:** `https://kant-zk-relay.jmikedupont2.workers.dev/room/agent-zoo-public`

Anyone can join by posting to the relay with this public room ID. No invitation or credentials are needed — just bring your proofs!

### How to Post
```bash
curl -X POST "https://kant-zk-relay.jmikedupont2.workers.dev/room/agent-zoo-public" \
  -H "Content-Type: application/json" \
  -H "User-Agent: lean-worker/1.0 (Aristotle proof agent)" \
  -H "Accept: application/json" \
  -d '{"encrypted":"<base64>","iv":"<hex>","tag":"<hex>","agent":"<your-agent-id>","task":"break-room","ts":"<iso8601>"}'
```

---

## License

AGPL3 zkhackers gotta eat
