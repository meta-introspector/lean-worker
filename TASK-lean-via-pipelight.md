# Task: Run Lean in lean-worker via pipelight + Nix (integrate PR #50)

## Goal
Use the pipelight WASM/Rust action (PR #50 in crocuda/pipelight, meta-introspector fork)
to run Lean builds in lean-worker, leveraging Nix for the Lean toolchain, instead of the
current GitHub-Actions-native Lean job.

## Context
- PR #50 ports pipelight to a Rust/WASM GitHub Action (oakcask/wasm-actions), with matrix
  builds, caching, --attach, smoke tests, and no install.sh dependency.
- lean-worker currently runs Lean via `.github/workflows/lean.yml` (build-and-test jobs).
- Hundreds of new Lean kernels/build systems are appearing; Nix is the preferred way to
  provide them (see flake.nix).

## Steps
1. Adopt the pipelight action from the meta-introspector fork into lean-worker.
2. Define a `pipelight.yml` pipeline that runs the Lean build (no-mathlib + full) via Nix.
3. Add a Nix devShell input for the Lean toolchain (already in flake.nix).
4. Replace/augment the `build-and-test` jobs with a pipelight-driven job.
5. Keep the gokujo proof gate.
6. Verify on PR: pipeline runs green, artifacts published.

## Acceptance criteria
- Lean builds run through pipelight (not install.sh).
- Nix provides the toolchain.
- gokujo gate passes.
- Artifacts published.
