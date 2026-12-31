module

public import Oqqo.Constraints
public import Ayxg.QfAbv.EnvProduct

@[expose] public section

namespace Oqqo
open Ayxg.QfAbv
variable [FPInterpretation]

/-- One typed slot in a fixed environment schema. -/
abbrev Slot (Γ : Ctx) := Σ s : TermSort, Var Γ s

/-- Reviewed schemas and valid-state domains are fixed independently of a mapping. -/
structure StateSpaces where
  source : Ctx
  target : Ctx
  sourceValid : Constraints source
  targetValid : Constraints target

/-- A state-only correspondence, represented as inspectable AYXG constraints.
It can relate fields, bit slices and memory without assigning every source slot
to a group. The expressions may read memory; they contain no transitions. -/
structure StateMapping (spaces : StateSpaces) where
  constraint : Constraints (spaces.source ++ spaces.target)

def StateMapping.Relates {spaces : StateSpaces} (m : StateMapping spaces)
    (source : Env spaces.source) (target : Env spaces.target) : Prop :=
  m.constraint.Holds (pairEnv source target)

/-- The source states whose representation is being mapped. -/
abbrev ValidSource (spaces : StateSpaces) :=
  { s : Env spaces.source // spaces.sourceValid.Holds s }

/-- An independently reviewed, explicit quotient of the valid source states.
Its equivalence is itself an AYXG expression; its laws require Lean proofs.
The target state is not quotiented. -/
structure SourceQuotient (spaces : StateSpaces) where
  equivalent : Constraints (spaces.source ++ spaces.source)
  equivalence : Equivalence (fun a b : ValidSource spaces =>
    equivalent.Holds (pairEnv a.val b.val))

def SourceQuotient.Relates {spaces : StateSpaces} (q : SourceQuotient spaces)
    (a b : Env spaces.source) : Prop :=
  q.equivalent.Holds (pairEnv a b)

/-- Every representative of a source class has exactly the same target
correspondences. Merely selecting one convenient representative is insufficient. -/
def StateMapping.RespectsQuotient {spaces : StateSpaces}
    (m : StateMapping spaces) (q : SourceQuotient spaces) : Prop :=
  ∀ s s' t,
    spaces.sourceValid.Holds s →
    spaces.sourceValid.Holds s' →
    spaces.targetValid.Holds t →
    q.Relates s s' → (m.Relates s t ↔ m.Relates s' t)

/-- Total in both directions, with one target per source state and one source
CLASS per target. Together with RespectsQuotient this is a bijection from the
explicit source quotient to the entire fixed valid target domain. -/
structure StateMapping.Bijective {spaces : StateSpaces}
    (m : StateMapping spaces) (q : SourceQuotient spaces) : Prop where
  forward : ∀ s, spaces.sourceValid.Holds s →
    ∃ t, spaces.targetValid.Holds t ∧ m.Relates s t ∧
      ∀ t', spaces.targetValid.Holds t' → m.Relates s t' → t' = t
  backward : ∀ t, spaces.targetValid.Holds t →
    ∃ s, spaces.sourceValid.Holds s ∧ m.Relates s t ∧
      ∀ s', spaces.sourceValid.Holds s' → m.Relates s' t →
        q.Relates s' s

/-- Only state correspondence is certified. Schemas, valid domains, and the
source quotient are fixed inputs, not choices made by a candidate mapping.
The explicit quotient identifies erased source information. Transition
correspondence is a separate obligation. -/
def LosslessStateMapping (spaces : StateSpaces) (q : SourceQuotient spaces) :=
  { mapping : StateMapping spaces //
    mapping.RespectsQuotient q ∧ mapping.Bijective q }

end Oqqo
