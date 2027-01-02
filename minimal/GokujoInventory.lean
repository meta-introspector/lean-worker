import Gokujo

/-!
# Declaration inventory driver (built on `Gokujo.Syn.parseFile`)

    gokujo-inventory  > inventory.tsv

One row per declaration found by Gokujo's parser:
`module  path  line  kind  name  modifiers  sorry_lines  native_lines`.
A `sorry` in a comment or a string literal is never reported
(`Gokujo.Syn.reported_holes_are_code`).
-/

open Gokujo

def main (argv : List String) : IO UInt32 := do
  let root := argv.headD "RequestProject"
  let files ← Sys.walkLean root
  let out ← IO.getStdout
  out.putStrLn "module\tpath\tline\tkind\tname\tmodifiers\tsorry_lines\tnative_lines"
  for f in files do
    let info := Syn.parseFile f (← Sys.readOr f)
    for d in info.decls do
      let nums (l : List Nat) := String.intercalate "," (l.map toString)
      out.putStrLn s!"{info.module}\t{info.path}\t{d.line}\t{d.kind}\t{d.name}\t{String.intercalate "," d.mods}\t{nums d.holes}\t{nums d.trusted}"
  return 0

