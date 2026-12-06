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

end Quosep.QProof
