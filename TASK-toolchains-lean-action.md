# Task: Nix + Lean toolchains (plus lean-action/elan where useful)

## Findings (as of now)
- `leanprover/lp` (main) toolchain: `leanprover/lean4:v4.38.0-rc2`
- `lean-dojo/LeanCopilot` (main) toolchain: `leanprover/lean4:v4.37.1`
- `leanprover/lean-action`: standard CI action (build/test/lint, lake-check paranoid, nanoda,
  axiom-audit). Useful, but secondary — the real requirement is Nix.
- `leanprover/elan`: toolchain manager (builds elan-init per-target).
- Current repo `minimal/lean-toolchain`: `leanprover/lean4:v4.28.0`.

## Priority: Nix
- lean-worker already has `flake.nix` with lean4 + mathlib4 inputs and a `devShell`.
- Add/extend Nix to provide the exact toolchains (v4.28, v4.37.1, v4.38-rc2) reproducibly
  via flake inputs or `nixpkgs` lean4 pins, and drive builds through the `elan-build` /
  pipelight pipelines.
- Port elan toolchain CI (matrix + `lake new`/`lake build` install test) into the Nix shell
  so builds are reproducible and nix-provided, not download-and-trust.

## Secondary
- Use lean-action (`lake-check: paranoid`, `axiom-audit: true`) for independent kernel checks.

## Acceptance
- Nix devShell provides each toolchain; builds run through pipelight/nix.
- gokujo gate passes; artifacts published.
