{
  description = "lean-worker — formal twin of an AI agent (Lean 4)";

  inputs = {
    nixpkgs.follows = "lean4-nix/nixpkgs";
    flake-parts.url = "github:hercules-ci/flake-parts";
    lean4-nix.url = "github:lenianiva/lean4-nix";
  };

  outputs = inputs @ {
    nixpkgs,
    flake-parts,
    lean4-nix,
    ...
  }:
    flake-parts.lib.mkFlake {inherit inputs;} {
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-darwin"
        "x86_64-linux"
      ];

      perSystem = {
        system,
        pkgs,
        ...
      }: let
        lake2nix = pkgs.callPackage lean4-nix.lake {};

        # Lake needs the dependency sources to resolve minimal/lakefile.toml.
        # RequestProject does not import mathlib, so the sources are enough:
        # no mathlib module is compiled.  This keeps `nix build` fast.
        manifest = builtins.fromJSON (builtins.readFile ./minimal/lake-manifest.json);
        mkSourceDep = info: let
          repo = builtins.fetchGit {
            inherit (info) url rev;
            shallow = true;
          };
          subDir = info.subDir or null;
          src =
            if subDir != null
            then "${repo}/${subDir}"
            else repo;
        in
          pkgs.stdenvNoCC.mkDerivation {
            name = "lake-dep-${info.name}-source";
            inherit src;
            dontBuild = true;
            installPhase = ''
              runHook preInstall
              mkdir -p "$out"
              cp -r --no-preserve=mode "./." "$out/"
              runHook postInstall
            '';
          };
        lakeDeps = builtins.listToAttrs (map (info: {
            name = info.name;
            value = mkSourceDep info;
          })
          manifest.packages);

        requestProject = lake2nix.mkPackage {
          name = "RequestProject";
          src = ./minimal;
          inherit lakeDeps;
          # The source-only dependency dirs come from the store read-only.
          # Lake needs to create a writable .lake inside each package dir.
          postConfigure = ''
            chmod -R u+w .lake/packages
          '';
        };
      in {
        _module.args.pkgs = import nixpkgs {
          inherit system;
          overlays = [(lean4-nix.readToolchainFile ./minimal/lean-toolchain)];
        };

        packages = {
          inherit requestProject;
          RequestProject = requestProject;
          default = requestProject;
        };

        devShells.default = pkgs.mkShell {
          packages = with pkgs.lean; [lean-all];
        };
      };
    };
}
