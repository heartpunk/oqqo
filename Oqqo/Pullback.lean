module

public import Oqqo.Mapping
public import Ayxg.QfAbv.SymbolicView

@[expose] public section

namespace Oqqo
open Ayxg.QfAbv

variable [FPInterpretation] {p : StateSpaces} {R : Ctx}

/-- Pull back the original valid domain. The retained domain stays fixed. -/
abbrev StateSpaces.pullback (spaces : StateSpaces) (v : SymbolicView R spaces.source) : StateSpaces :=
  ⟨R, spaces.target, spaces.sourceValid.subst v, spaces.targetValid⟩

def SourceQuotient.pullback (q : SourceQuotient p) (v : SymbolicView R p.source) :
    SourceQuotient (p.pullback v) where
  equivalent := q.equivalent.subst (SymbolicView.product v v)
  equivalence := by
    let lift : ValidSource (p.pullback v) → ValidSource p :=
      fun x => ⟨Subst.eval v x.val, (Constraints.holds_subst v _ _).mp x.property⟩
    have eqv (x y : ValidSource (p.pullback v)) :
        (q.equivalent.subst (SymbolicView.product v v)).Holds (pairEnv x.val y.val) ↔
          q.Relates (lift x).val (lift y).val := by
      rw [Constraints.holds_subst, SymbolicView.eval_product]
      rfl
    exact ⟨fun x => (eqv x x).mpr (q.equivalence.refl (lift x)),
      fun {x y} h => (eqv y x).mpr (@q.equivalence.symm (lift x) (lift y) ((eqv x y).mp h)),
      fun {x y z} h k => (eqv x z).mpr (@q.equivalence.trans (lift x) (lift y) (lift z) ((eqv x y).mp h) ((eqv y z).mp k))⟩

theorem SourceQuotient.pullback_relates (q : SourceQuotient p) (v : SymbolicView R p.source)
    (a b : Env R) :
    (q.pullback v).Relates a b ↔ q.Relates (Subst.eval v a) (Subst.eval v b) := by
  unfold SourceQuotient.Relates
  change (q.equivalent.subst _).Holds _ ↔ _
  rw [Constraints.holds_subst, SymbolicView.eval_product]

def StateMapping.pullback (m : StateMapping p) (v : SymbolicView R p.source) :
    StateMapping (p.pullback v) :=
  ⟨m.constraint.subst (SymbolicView.product v (fun x => .var x))⟩

theorem StateMapping.pullback_relates (m : StateMapping p) (v : SymbolicView R p.source)
    (a : Env R) (b : Env p.target) :
    (m.pullback v).Relates a b ↔ m.Relates (Subst.eval v a) b := by
  unfold StateMapping.Relates
  change (m.constraint.subst _).Holds _ ↔ _
  rw [Constraints.holds_subst, SymbolicView.eval_product, SymbolicView.eval_vars]

/-- Only the backward direction needs the section: each original representative
has a residual representative. No claim that it is reachable is needed here. -/
def LosslessStateMapping.pullback {q : SourceQuotient p} (m : LosslessStateMapping p q)
    (v : SymbolicView R p.source) (embed : Env p.source → Env R)
    (restore : ∀ s, Subst.eval v (embed s) = s) :
    LosslessStateMapping (p.pullback v) (q.pullback v) := by
  have valid (x : Env R) : (p.pullback v).sourceValid.Holds x ↔
      p.sourceValid.Holds (Subst.eval v x) := Constraints.holds_subst v _ x
  have rel := m.val.pullback_relates v
  have eqv := q.pullback_relates v
  refine ⟨m.val.pullback v, ?_, ?_, ?_⟩
  · intro a b t ha hb ht hab
    exact (rel a t).trans ((m.property.1 _ _ t ((valid a).mp ha) ((valid b).mp hb) ht
      ((eqv a b).mp hab)).trans (rel b t).symm)
  · intro a ha
    obtain ⟨t, ht, h, unique⟩ := m.property.2.forward _ ((valid a).mp ha)
    exact ⟨t, ht, (rel a t).mpr h, fun u hu k => unique u hu ((rel a u).mp k)⟩
  · intro t ht
    obtain ⟨s, hs, h, unique⟩ := m.property.2.backward t ht
    refine ⟨embed s, (valid _).mpr ?_, (rel _ t).mpr ?_, ?_⟩
    · rw [restore]; exact hs
    · rw [restore]; exact h
    · intro b hb k
      apply (eqv b _).mpr
      rw [restore]
      exact unique _ ((valid b).mp hb) ((rel b t).mp k)

end Oqqo
