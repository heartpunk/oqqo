import Lake
open Lake DSL

package oqqo

require ayxg from git "https://github.com/heartpunk/ayxg.git" @ "7ccb93217f972c4c59b5929ded85b0312d9e4d87"

@[default_target]
lean_lib Oqqo where
  globs := #[`Oqqo.*]
  leanOptions := #[⟨`weak.linter.concreteInstances, false⟩]
