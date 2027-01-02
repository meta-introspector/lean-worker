/-
# External anchors and the module import graph (companion to MicroGokujo)

    lake env lean --run ExternalAnchors.lean    ...

Reads the used-constant TSV written by `microgokujo deps`, imports the same
modules, and writes
* `anchors.tsv`: one MicroGokujo-format row `\t\t\t` (empty
  used list) for every constant that the project's constants use but that is
  defined outside the TSV — so `synth_interfaces.py` can map those leaves to the
  module that defines them;
* `modgraph.tsv`: `\t` for every module in the
  environment (direct imports), used to drop imports implied by other imports.
-/
import Lean
open Lean

def kindOf : ConstantInfo → String
  | .axiomInfo  _ => "axiom"
  | .defnInfo   _ => "def"
  | .thmInfo    _ => "theorem"
  | .opaqueInfo _ => "opaque"
  | .quotInfo   _ => "quot"
  | .inductInfo _ => "inductive"
  | .ctorInfo   _ => "ctor"
  | .recInfo    _ => "recursor"

def main (args : List String) : IO UInt32 := do
  match args with
  | depsPath :: anchorsPath :: graphPath :: mods =>
    initSearchPath (← Lean.findSysroot)
    let env ← importModules (mods.toArray.map fun s => { module := s.toName }) {}
    let mut defined : Std.HashSet String := {}
    let mut used : Std.HashSet String := {}
    for line in (← IO.FS.readFile depsPath).splitOn "\n" do
      match line.splitOn "\t" with
      | _ :: n :: _ :: us :: _ =>
        defined := defined.insert n
        for u in us.splitOn "," do
          if u != "" then used := used.insert u
      | _ => pure ()
    let h ← IO.FS.Handle.mk anchorsPath .write
    let mut n := 0
    for u in used do
      if defined.contains u then continue
      let nm := u.toName
      let some ci := env.find? nm | continue
      let some idx := env.getModuleIdxFor? nm | continue
      let m := env.header.moduleNames[idx.toNat]!
      h.putStrLn s!"{m}\t{u}\t{kindOf ci}\t"
      n := n + 1
    let g ← IO.FS.Handle.mk graphPath .write
    for i in [:env.header.moduleNames.size] do
      let m := env.header.moduleNames[i]!
      let imps := env.header.moduleData[i]!.imports.map (·.module.toString)
      g.putStrLn s!"{m}\t{String.intercalate "," imps.toList}"
    IO.eprintln s!"anchors: {n} external constants; modules: {env.header.moduleNames.size}"
    return 0
  | _ => IO.eprintln "usage: ExternalAnchors    ..."; return 1

