# Task: Port pipelight to a Rust GitHub Action (oakcask/wasm-actions)

## Goal
Port the `pipelight` CLI into a pure Rust GitHub Action built on the
`oakcask/wasm-actions` framework (Rust -> WASM action), and integrate it so the
Lean-CI pipelight job no longer depends on `curl https://pipelight.dev/install.sh | sh`
(which fails: `Could not resolve host: pipelight.dev`).

## Context
- Repo: `meta-introspector/lean-worker`
- Current work (already pushed to branch `kilo/leafy-cell-use`):
  - `.github/actions/setup-pipelight/action.yml` — builds pipelight from source with cargo.
  - `.github/workflows/pipelight-build.yml` — standalone native + WASM build, uploads artifacts.
  - `.github/workflows/lean.yml` — `pipelight` job uses the setup action instead of install.sh.
- Framework reference: `oakcask/wasm-actions` (Rust library for writing GitHub Actions
  in Rust that compile to WASM). Demo: `oakcask/gh-token-gen`. Docs are sparse / "coming soon".
- Target repo for the port: `meta-introspector/wasm-actions` (user's fork, branch `main`).

## Environment constraints
- No Lean toolchain locally (`lake`/`lean` not installed); cannot run `lake build`.
- `gh api` against GitHub sometimes returns HTTP 502; retry if needed.
- Commands must have a <= 3m30s timeout.

## Steps
1. Fork/clone `meta-introspector/wasm-actions` (branch `main`).
2. Inspect the `wasm-actions` crate API and the `gh-token-gen` demo to learn how to
   declare an action (inputs/outputs, entrypoint, WASM build).
3. Port the pipelight functionality into that repo as a Rust action that builds/runs
   pipelight (ideally from source like the current composite action, or invoking a
   binary the action produces).
4. Add CI/build steps that compile the action to WASM and publish the artifact.
5. Update `meta-introspector/lean-worker` so the `pipelight` job in
   `.github/workflows/lean.yml` uses this new Rust/WASM action instead of the
   setup-pipelight composite action and the install.sh script.
6. Verify on a PR: the `pipelight` job succeeds (no piped-install / DNS dependency),
   and the native + WASM binaries publish.

## Acceptance criteria
- `pipelight` job green in `lean.yml`.
- Rust action builds for WASM and produces runnable binaries.
- Binaries published (native + WASM) as workflow artifacts.
- No reliance on `pipelight.dev/install.sh`.

## Files touched
- `.github/workflows/pipelight-build.yml`
- `.github/actions/setup-pipelight/action.yml`
- `.github/workflows/lean.yml`
- new Rust action project in `meta-introspector/wasm-actions`
