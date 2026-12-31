import Lake
open Lake DSL

package oqqo

require ayxg from git "https://github.com/heartpunk/ayxg.git" @ "ba92bb3094390fce6b3d361d86d98f955d377463"

@[default_target]
lean_lib Oqqo where
  globs := #[`Oqqo.*]
  leanOptions := #[⟨`weak.linter.concreteInstances, false⟩]
