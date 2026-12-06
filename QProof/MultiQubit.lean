import QProof.Semantics

namespace Quosep.QProof

/-- Exchange the values of two distinct qubit positions in a basis assignment. -/
def swapQubitBasis {n : Nat} (basis : QubitBasis n)
    (left right : Fin n) : QubitBasis n :=
  fun index =>
    if index = left then basis right
    else if index = right then basis left
    else basis index

/-- Swapping two distinct basis positions is an involution. -/
theorem swapQubitBasis_involution {n : Nat} (basis : QubitBasis n)
    (left right : Fin n) (distinct : left ≠ right) :
    swapQubitBasis (swapQubitBasis basis left right) left right = basis := by
  funext index
  by_cases hleft : index = left
  · subst index
    simp [swapQubitBasis, distinct, Ne.symm distinct]
  · by_cases hright : index = right
    · subst index
      simp [swapQubitBasis, Ne.symm distinct]
    · simp [swapQubitBasis, hleft, hright]

/-- Apply the QCI CZ gate to an arbitrary n-qubit state. Its phase is
negative exactly on basis states where both target bits are one. -/
def applyCZ {n : Nat} (left right : Fin n) (state : QubitState n) :
    QubitState n :=
  fun basis =>
    if basis left && basis right then -state basis else state basis

/-- CZ is self-inverse for every pair of distinct target qubits. -/
theorem applyCZ_involution {n : Nat} (left right : Fin n)
    (state : QubitState n) :
    applyCZ left right (applyCZ left right state) = state := by
  funext basis
  by_cases active : basis left && basis right <;>
    simp [applyCZ, active]

/-- Apply the QCI SWAP gate by exchanging the two corresponding basis
coordinates. The amplitudes themselves are unchanged. -/
def applySWAP {n : Nat} (left right : Fin n) (state : QubitState n) :
    QubitState n :=
  fun basis => state (swapQubitBasis basis left right)

/-- SWAP is self-inverse when its target qubits are distinct. -/
theorem applySWAP_involution {n : Nat} (left right : Fin n)
    (state : QubitState n) (distinct : left ≠ right) :
    applySWAP left right (applySWAP left right state) = state := by
  funext basis
  simp [applySWAP, swapQubitBasis_involution, distinct]

/-- The two multi-qubit gate constructors currently formalized for QCI 1.0. -/
inductive QciTwoQubitGate
  | Cz
  | Swap
  deriving DecidableEq, Repr

/-- Apply a QCI two-qubit gate to an n-qubit state. The QCI validator
supplies distinct, in-range target positions. -/
def QciTwoQubitGate.apply {n : Nat} (gate : QciTwoQubitGate)
    (left right : Fin n) (state : QubitState n) : QubitState n :=
  match gate with
  | .Cz => applyCZ left right state
  | .Swap => applySWAP left right state

/-- Both QCI two-qubit gates in this model are involutions. -/
theorem QciTwoQubitGate.apply_involution {n : Nat}
    (gate : QciTwoQubitGate) (left right : Fin n)
    (state : QubitState n) (distinct : left ≠ right) :
    gate.apply left right (gate.apply left right state) = state := by
  cases gate with
  | Cz =>
      exact applyCZ_involution left right state
  | Swap =>
      exact applySWAP_involution left right state distinct

/-- Swapping two target positions preserves a disjoint set of control predicates. -/
theorem controlsMatch_swapQubitBasis {n : Nat}
    (controls : List (QciControl n)) (basis : QubitBasis n)
    (left right : Fin n)
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ left ∧ control.1 ≠ right) :
    controlsMatch controls (swapQubitBasis basis left right) ↔
      controlsMatch controls basis := by
  constructor
  · intro hmatch
    intro control member
    have hleft := (disjoint control member).1
    have hright := (disjoint control member).2
    simpa [swapQubitBasis, hleft, hright] using hmatch control member
  · intro hmatch
    intro control member
    have hleft := (disjoint control member).1
    have hright := (disjoint control member).2
    simpa [swapQubitBasis, hleft, hright] using hmatch control member

/-- A controlled SWAP exchanges two target bits only when all control
predicates match. The QCI validator guarantees controls are target-disjoint. -/
noncomputable def applyControlledSWAP {n : Nat} (left right : Fin n)
    (controls : List (QciControl n)) (state : QubitState n) : QubitState n := by
  classical
  exact fun output =>
    if controlsMatch controls output then
      state (swapQubitBasis output left right)
    else
      state output

/-- Two identical controlled-SWAP operations cancel exactly, for any
positive/negative controls disjoint from both targets. -/
theorem applyControlledSWAP_involution {n : Nat}
    (left right : Fin n) (controls : List (QciControl n))
    (state : QubitState n)
    (distinct : left ≠ right)
    (disjoint : ∀ control, control ∈ controls →
      control.1 ≠ left ∧ control.1 ≠ right) :
    applyControlledSWAP left right controls
      (applyControlledSWAP left right controls state) = state := by
  classical
  funext output
  by_cases active : controlsMatch controls output
  · have activeAfter : controlsMatch controls (swapQubitBasis output left right) :=
      (controlsMatch_swapQubitBasis controls output left right disjoint).2 active
    simp [applyControlledSWAP, active, activeAfter, swapQubitBasis_involution, distinct]
  · simp [applyControlledSWAP, active]

/-- A controlled-SWAP circuit operation with a pair of target positions
and positive/negative control predicates. -/
structure QciControlledSWAPOperation (n : Nat) where
  left : Fin n
  right : Fin n
  controls : List (QciControl n)
  distinct : left ≠ right
  disjoint : ∀ control, control ∈ controls →
    control.1 ≠ left ∧ control.1 ≠ right

/-- Execute one controlled-SWAP operation. -/
noncomputable def applyQciControlledSWAPOperation {n : Nat}
    (operation : QciControlledSWAPOperation n) (state : QubitState n) :
    QubitState n :=
  applyControlledSWAP operation.left operation.right operation.controls state

/-- Execute a sequence of controlled-SWAP operations in source order. -/
noncomputable def applyQciControlledSWAPSequence {n : Nat}
    (operations : List (QciControlledSWAPOperation n))
    (initial : QubitState n) : QubitState n :=
  operations.foldl (fun state operation =>
    applyQciControlledSWAPOperation operation state) initial

/-- Concatenated controlled-SWAP sequences execute the first list and
then the second list. -/
theorem applyQciControlledSWAPSequence_append {n : Nat}
    (before after : List (QciControlledSWAPOperation n))
    (initial : QubitState n) :
    applyQciControlledSWAPSequence (before ++ after) initial =
      applyQciControlledSWAPSequence after
        (applyQciControlledSWAPSequence before initial) := by
  simp [applyQciControlledSWAPSequence, List.foldl_append]

/-- Two identical controlled-SWAP operations can be deleted from any
position in an arbitrary surrounding controlled-SWAP sequence. The
surrounding operations may use different targets and control predicates. -/
theorem qciControlledSWAP_pair_cancellation_context {n : Nat}
    (operation : QciControlledSWAPOperation n)
    (before after : List (QciControlledSWAPOperation n))
    (initial : QubitState n) :
    applyQciControlledSWAPSequence
      (before ++ [operation, operation] ++ after) initial =
    applyQciControlledSWAPSequence (before ++ after) initial := by
  have pairCancels (state : QubitState n) :
      applyQciControlledSWAPSequence [operation, operation] state = state := by
    change applyQciControlledSWAPOperation operation
      (applyQciControlledSWAPOperation operation state) = state
    exact applyControlledSWAP_involution operation.left operation.right
      operation.controls state operation.distinct operation.disjoint
  calc
    applyQciControlledSWAPSequence
        (before ++ [operation, operation] ++ after) initial =
      applyQciControlledSWAPSequence after
        (applyQciControlledSWAPSequence (before ++ [operation, operation]) initial) := by
          rw [applyQciControlledSWAPSequence_append]
    _ = applyQciControlledSWAPSequence after
        (applyQciControlledSWAPSequence [operation, operation]
          (applyQciControlledSWAPSequence before initial)) := by
          rw [applyQciControlledSWAPSequence_append]
    _ = applyQciControlledSWAPSequence after
        (applyQciControlledSWAPSequence before initial) := by
          rw [pairCancels]
    _ = applyQciControlledSWAPSequence (before ++ after) initial := by
          symm
          exact applyQciControlledSWAPSequence_append before after initial


/-- Two identical QCI CZ or SWAP operations cancel exactly, and the
rewrite remains valid under arbitrary preceding and following state
transformations. The QCI validator supplies distinct, in-range targets. -/
theorem qciTwoQubitInvolution_context {n : Nat}
    (gate : QciTwoQubitGate) (left right : Fin n)
    (distinct : left ≠ right)
    (before after : QubitState n → QubitState n)
    (initial : QubitState n) :
    after (gate.apply left right (gate.apply left right (before initial))) =
      after (before initial) := by
  have pairIdentity (state : QubitState n) :
      gate.apply left right (gate.apply left right state) = state :=
    QciTwoQubitGate.apply_involution gate left right state distinct
  exact congrArg after (pairIdentity (before initial))

end Quosep.QProof
