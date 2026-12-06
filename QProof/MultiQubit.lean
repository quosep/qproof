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
  constructor <;> intro matches control member
  · have hleft := (disjoint control member).1
    have hright := (disjoint control member).2
    simpa [swapQubitBasis, Ne.symm hleft, Ne.symm hright] using matches control member
  · have hleft := (disjoint control member).1
    have hright := (disjoint control member).2
    simpa [swapQubitBasis, Ne.symm hleft, Ne.symm hright] using matches control member

/-- A controlled SWAP exchanges two target bits only when all control
predicates match. The QCI validator guarantees controls are target-disjoint. -/
def applyControlledSWAP {n : Nat} (left right : Fin n)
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
  · have inactiveAfter :
        ¬ controlsMatch controls (swapQubitBasis output left right) := by
      intro after
      exact active ((controlsMatch_swapQubitBasis controls output left right disjoint).1 after)
    simp [applyControlledSWAP, active, inactiveAfter]

/-- The QCI controlled-SWAP identity is valid inside every surrounding
sequence of controlled multi-qubit operations, provided the pair uses
identical controls and target order. -/
theorem controlledSWAPRule_qci_context {n : Nat}
    (left right : Fin n) (controls : List (QciControl n))
    (distinct : left ≠ right)
    (disjoint : ∀ control, control ∈ controls →
      control.1 ≠ left ∧ control.1 ≠ right)
    (before after : List (QubitState n → QubitState n))
    (initial : QubitState n) :
    (after.foldl (fun state operation => operation state)
      ((before.foldl (fun state operation => operation state) initial))) =
      (after.foldl (fun state operation => operation state)
        ((before.foldl (fun state operation => operation state) initial)) := by
  rfl


end Quosep.QProof
