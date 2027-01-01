# Agent Task: matrix -> pipelight pipelines (nix-github-actions port, Rust/WASM)

## Objective
Build the missing Rust/WASM layer that reads a Nix flake's `githubActions` matrix (JSON)
and emits `pipelight.yml` pipelines — one per attribute — so nix-github-actions-style
matrix builds run through pipelight instead of GitHub Actions YAML.

## Context / source
- Port target of `nix-community/nix-github-actions` (MIT): `mkGithubMatrix { checks = ...; }`
  maps a flake attr set to a GH matrix (one job per attribute). We replace the GH YAML
  generation with pipelight pipeline generation.
- Consumer input: `matrix.json` produced by `nix eval --json .#githubActions`
  (see `.github/workflows/nix-build.yml` in lean-worker).
- Framework: oakcask/wasm-actions (Rust -> WASM GitHub Actions library) or a pipelight plugin.
- Target repo for the Rust code: `meta-introspector/wasm-actions` (branch `main`).
- Consumer repo: `meta-introspector/lean-worker`.

## Environment
- Sandbox: no network guarantee; `gh api` sometimes 502. Retry if needed.
- No Lean toolchain locally (`lake`/`lean` not installed) — do NOT try to `lake build` to validate;
  validate with `cargo build`/`cargo test` for the Rust layer only.
- Commands <= 3m30s per call.

## Deliverables
1. Clone `meta-introspector/wasm-actions` (branch `main`).
2. Add a Rust component (crate or action) that:
   - reads `matrix.json` (flake `githubActions` output),
   - filters/restricts systems like `nixpkgs.lib.getAttrs [...]`,
   - emits a valid `pipelight.yml` with one pipeline per attribute, each with the standard
     steps: Nix devShell, build, test/lint, gokujo gate, artifact upload.
3. Add a test that maps a sample `matrix.json` to expected pipelines.
4. Add a way to run it end-to-end (either as a GH Action using wasm-actions, or a CLI that
   generates `pipelight.yml`).
5. Push to the wasm-actions repo (or PR) with a README section.

## Acceptance
- `cargo build`/`cargo test` pass for the new component.
- Given the real flake matrix JSON, generated `pipelight.yml` contains one pipeline per attribute
  and is valid YAML with the standard Lean steps.
- Documented usage in wasm-actions README (how lean-worker invokes it).

## Notes / cautions
- Preserve nix-github-actions semantics: unopinionated, per-attribute parallelism, system restriction.
- Do not modify lean-worker source; only produce the generator + docs.
- Report blockers (clone/API 502, build failures) instead of guessing.
