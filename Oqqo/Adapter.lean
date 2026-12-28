module

public import Ayxg.QfAbv.Step

@[expose] public section
namespace Oqqo
open Ayxg.QfAbv
variable {H G : Ctx} [FPInterpretation]

/-- Pull a question back through a partial reading. An inadmissible
    input has no witness, even for the constantly true question. -/
def preimage (a : QFAbvAdapter H G) (q : Expr G .bool) : Expr H .bool :=
  .boolAnd a.guard (Expr.subst a.update.toSubst q)

theorem preimage_iff (a : QFAbvAdapter H G)
    (q : Expr G .bool) (h : Env H) :
    Eval.evalBool h (preimage a q) = true ↔
      ∃ g, a.denotes h g ∧ Eval.evalBool g q = true := by
  simp [preimage, QFAbvAdapter.denotes, Eval.evalBool, Eval.eval, Expr.eval_subst,
    StateUpdate.eval_eq_subst_eval, and_assoc]

/-- A concrete witness uses the very same update as the symbolic question. -/
def populate (a : QFAbvAdapter H G) (h : Env H) : Option (Env G) :=
  if Eval.evalBool h a.guard then some (a.update.eval h) else none

theorem populate_iff (a : QFAbvAdapter H G) (h : Env H) (g : Env G) :
    populate a h = some g ↔ a.denotes h g := by
  cases hg : Eval.eval h a.guard <;> simp [populate, QFAbvAdapter.denotes, hg]

theorem preimage_populate (a : QFAbvAdapter H G) (q : Expr G .bool) (h : Env H) :
    Eval.evalBool h (preimage a q) = true ↔
      ∃ g, populate a h = some g ∧ Eval.evalBool g q = true := by
  simp only [preimage_iff, populate_iff]

end Oqqo
