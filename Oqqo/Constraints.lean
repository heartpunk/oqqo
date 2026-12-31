module

public import Ayxg.QfAbv.Subst

@[expose] public section

namespace Oqqo
open Ayxg.QfAbv

/-- Inspectable finite families of AYXG constraints. A bound bit vector is a
logical index, not a slot in either machine's state. -/
inductive Constraints : Ctx → Type where
  | atom : Expr Γ .bool → Constraints Γ
  | and : Constraints Γ → Constraints Γ → Constraints Γ
  | forallBv (name : String) (width : Nat) :
      Constraints (⟨name, .bv width⟩ :: Γ) → Constraints Γ

namespace Constraints

/-- Lift a substitution under a logical binder, preserving the bound index. -/
def liftSubst (d : Decl) (σ : Subst S T) : Subst (d :: S) (d :: T) :=
  fun {sort} v => by
    cases v with
    | here => exact .var .here
    | there v => exact Expr.weaken d (σ v)

/-- Substitute free state variables throughout an inspectable constraint. -/
def subst (σ : Subst S T) : Constraints S → Constraints T
  | .atom e => .atom (e.subst σ)
  | .and a b => .and (subst σ a) (subst σ b)
  | .forallBv name width body =>
      .forallBv name width (subst (liftSubst ⟨name, .bv width⟩ σ) body)

def Holds [FPInterpretation] : Constraints Γ → Env Γ → Prop
  | .atom e, env => Eval.evalBool env e = true
  | .and a b, env => a.Holds env ∧ b.Holds env
  | .forallBv _ width body, env => ∀ index : BitVec width, body.Holds (.cons index env)

theorem eval_liftSubst [FPInterpretation] (d : Decl) (σ : Subst S T)
    (index : Denote d.sort) (env : Env T) :
    Subst.eval (liftSubst d σ) (.cons index env) = .cons index (Subst.eval σ env) := by
  simp [Subst.eval, liftSubst, Eval.eval, Env.lookup, Subst.eval_weaken]

/-- Constraint substitution has the same meaning as evaluating its
substitution first, including under logical address binders. -/
theorem holds_subst [FPInterpretation] (σ : Subst S T) (c : Constraints S)
    (env : Env T) : (c.subst σ).Holds env ↔ c.Holds (Subst.eval σ env) := by
  induction c generalizing T with
  | atom e => simp [subst, Holds, Eval.evalBool, Expr.eval_subst]
  | and a b ihA ihB => simp [subst, Holds, ihA, ihB]
  | forallBv name width body ih =>
      simp only [subst, Holds]
      constructor <;> intro h index
      · have := (ih (liftSubst ⟨name, .bv width⟩ σ) (.cons index env)).mp (h index)
        simpa [eval_liftSubst] using this
      · apply (ih (liftSubst ⟨name, .bv width⟩ σ) (.cons index env)).mpr
        simpa [eval_liftSubst] using h index

def singleton (e : Expr Γ .bool) : Constraints Γ := .atom e

def cons (e : Expr Γ .bool) (tail : Constraints Γ) : Constraints Γ :=
  .and (.atom e) tail

/-- Instantiate a logical address with an AYXG expression. This substitutes
the address; it does not add a machine-state slot. -/
def indexSubst {name : String} {width : Nat}
    (index : Expr Γ (.bv width)) : Subst (⟨name, .bv width⟩ :: Γ) Γ :=
  fun {s} v => by
    cases v with
    | here => exact index
    | there v => exact .var v

def instantiateBv {name : String} {width : Nat}
    (body : Expr (⟨name, .bv width⟩ :: Γ) .bool)
    (index : Expr Γ (.bv width)) : Expr Γ .bool :=
  body.subst (indexSubst index)

private theorem env_ext {Γ : Ctx} (a b : Env Γ)
    (h : ∀ s (v : Var Γ s), Env.lookup a v = Env.lookup b v) : a = b := by
  induction Γ with
  | nil => cases a; cases b; rfl
  | cons d Γ ih =>
    cases a with
    | cons av ar =>
      cases b with
      | cons bv br =>
        have hv := h _ .here
        have hr := ih ar br (fun s v => h s (.there v))
        cases hv; cases hr; rfl

theorem eval_indexSubst [FPInterpretation] {name : String} {width : Nat}
    (index : Expr Γ (.bv width)) (env : Env Γ) :
    Subst.eval (indexSubst (name := name) index) env =
      (Env.cons (d := ⟨name, .bv width⟩) (Eval.eval env index) env) := by
  apply env_ext
  intro s v
  rw [Subst.eval_lookup]
  cases v <;> rfl

/-- Instantiate a whole indexed constraint, preserving nested conjunctions and
binders. The address expression is taken from the source computation. -/
def instantiateFamily {name : String} {width : Nat}
    (body : Constraints (⟨name, .bv width⟩ :: Γ))
    (index : Expr Γ (.bv width)) : Constraints Γ :=
  body.subst (indexSubst index)

theorem instantiateFamily_sound [FPInterpretation] {name : String} {width : Nat}
    (body : Constraints (⟨name, .bv width⟩ :: Γ))
    (index : Expr Γ (.bv width)) (env : Env Γ)
    (h : (Constraints.forallBv name width body).Holds env) :
    (instantiateFamily body index).Holds env := by
  apply (holds_subst (indexSubst index) body env).mpr
  rw [eval_indexSubst]
  exact h (Eval.eval env index)

theorem eval_instantiateBv [FPInterpretation] {name : String} {width : Nat}
    (body : Expr (⟨name, .bv width⟩ :: Γ) .bool)
    (index : Expr Γ (.bv width)) (env : Env Γ) :
    Eval.evalBool env (instantiateBv body index) =
      Eval.evalBool (.cons (Eval.eval env index) env) body := by
  change Eval.eval env (body.subst (indexSubst index)) =
    Eval.eval (.cons (Eval.eval env index) env) body
  rw [Expr.eval_subst, eval_indexSubst]

theorem instantiateBv_sound [FPInterpretation] {name : String} {width : Nat}
    (body : Expr (⟨name, .bv width⟩ :: Γ) .bool)
    (index : Expr Γ (.bv width)) (env : Env Γ)
    (h : (Constraints.forallBv name width (.atom body)).Holds env) :
    Eval.evalBool env (instantiateBv body index) = true := by
  rw [eval_instantiateBv]
  exact h (Eval.eval env index)

@[simp] theorem holds_singleton [FPInterpretation] (e : Expr Γ .bool) (env : Env Γ) :
    (singleton e).Holds env ↔ Eval.evalBool env e = true := Iff.rfl

@[simp] theorem holds_cons [FPInterpretation] (e : Expr Γ .bool)
    (tail : Constraints Γ) (env : Env Γ) :
    (cons e tail).Holds env ↔ Eval.evalBool env e = true ∧ tail.Holds env := Iff.rfl

end Constraints
end Oqqo
