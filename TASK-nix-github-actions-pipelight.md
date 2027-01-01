# Task: Port nix-github-actions to the pipelight Rust/WASM framework

## Source: nix-community/nix-github-actions
- MIT-licensed Nix library (`mkGithubMatrix`) + templates that turn a flake attr set
  (`checks`/`packages`) into a GitHub Actions matrix (one job per attribute, parallel).
- Not an action itself: a library of templates + a Nix lib; you install Nix your way.
- Docs: flake.nix input `nix-github-actions.url`, `githubActions = lib.mkGithubMatrix { checks = self.packages; };`,
  restrict systems via `nixpkgs.lib.getAttrs [...]`, template in `./.github/workflows`.

## Goal
Port the "turn a Nix attr set into a matrix" concept into our pipelight (Rust/WASM) framework,
replacing GitHub Actions YAML generation with pipelight pipeline generation:
- A Nix evaluation step extracts the attr set (e.g. `flake show`/`nix eval`) to JSON.
- The pipelight/Rust layer turns that JSON into pipelight pipelines (one per attribute),
  with the same build/test/lint steps, caching, artifacts, and matrix parallelism.
- Parity targets: nix flake input, mkGithubMatrix equivalent, system restriction, template reuse.

## Steps
1. Add `nix-github-actions` as a Nix input in lean-worker flake; produce a JSON matrix from the flake.
2. Build a small Rust component (on oakcask/wasm-actions or a pipelight plugin) that reads that JSON
   and emits pipelight pipelines.
3. Wire into `nix-build.yml` / `elan-build.yml` so the matrix runs through pipelight (parallel jobs).
4. Validate parity: each flake attr produces a pipelight pipeline equivalent to its GH job.

## Acceptance
- Flake attr set -> pipelight pipelines (per-attribute, parallel).
- Builds reproducible via Nix; gokujo gate passes; artifacts published.
