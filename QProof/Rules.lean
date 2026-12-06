import QProof.Semantics
import QProof.MultiQubit

namespace Quosep.QProof

/-- Stable identifiers exported to downstream rewrite tooling. -/
inductive RuleId
  | pauliXInvolution
  | pauliYInvolution
  | pauliZInvolution
  | phaseSAdjointInverse
  | phaseTAdjointInverse
  | phaseSSquareZ
  | hadamardInvolution
  | controlledSwapInvolution
deriving DecidableEq, Repr

def RuleId.stableName : RuleId → String
  | .pauliXInvolution => "pauli.x.involution"
  | .pauliYInvolution => "pauli.y.involution"
  | .pauliZInvolution => "pauli.z.involution"
  | .phaseSAdjointInverse => "phase.s.adjoint-inverse"
  | .phaseTAdjointInverse => "phase.t.adjoint-inverse"
  | .phaseSSquareZ => "phase.s.square-z"
  | .hadamardInvolution => "hadamard.involution"
  | .controlledSwapInvolution => "controlled-swap.involution"

/-- Rule versions are independent of Lean declaration names. -/
def RuleId.version (_ : RuleId) : Nat := 1

inductive EquivalenceKind
  | exactOperator
  | upToGlobalPhase
deriving DecidableEq, Repr

structure RuleDescriptor where
  id : RuleId
  version : Nat
  equivalence : EquivalenceKind
  theoremRef : String
  circuitContextTheoremRef : String
  controlledCircuitContextTheoremRef : String
  precondition : Prop

def pauliXRule : RuleDescriptor :=
  ⟨.pauliXInvolution, 1, .exactOperator, "Quosep.QProof.pauliXRule_sound", "Quosep.QProof.pauliXRule_qci_embedded_context", "Quosep.QProof.pauliXRule_qci_controlled_embedded_context", True⟩

def pauliYRule : RuleDescriptor :=
  ⟨.pauliYInvolution, 1, .exactOperator, "Quosep.QProof.pauliYRule_sound", "Quosep.QProof.pauliYRule_qci_embedded_context", "Quosep.QProof.pauliYRule_qci_controlled_embedded_context", True⟩

def pauliZRule : RuleDescriptor :=
  ⟨.pauliZInvolution, 1, .exactOperator, "Quosep.QProof.pauliZRule_sound", "Quosep.QProof.pauliZRule_qci_embedded_context", "Quosep.QProof.pauliZRule_qci_controlled_embedded_context", True⟩

def phaseSAdjointInverseRule : RuleDescriptor :=
  ⟨.phaseSAdjointInverse, 1, .exactOperator, "Quosep.QProof.phaseSAdjointInverseRule_sound", "Quosep.QProof.phaseSAdjointInverseRule_qci_embedded_context_both_orders", "Quosep.QProof.phaseSAdjointInverseRule_qci_controlled_embedded_context_both_orders", True⟩

def phaseTAdjointInverseRule : RuleDescriptor :=
  ⟨.phaseTAdjointInverse, 1, .exactOperator, "Quosep.QProof.phaseTAdjointInverseRule_sound", "Quosep.QProof.phaseTAdjointInverseRule_qci_embedded_context_both_orders", "Quosep.QProof.phaseTAdjointInverseRule_qci_controlled_embedded_context_both_orders", True⟩

def phaseSSquareZRule : RuleDescriptor :=
  ⟨.phaseSSquareZ, 1, .exactOperator, "Quosep.QProof.phaseSSquareZRule_sound", "Quosep.QProof.phaseSSquareZRule_qci_embedded_context", "Quosep.QProof.phaseSSquareZRule_qci_controlled_embedded_context", True⟩

def hadamardInvolutionRule : RuleDescriptor :=
  ⟨.hadamardInvolution, 1, .exactOperator, "Quosep.QProof.hadamardInvolutionRule_sound", "Quosep.QProof.hadamardInvolutionRule_qci_embedded_context", "Quosep.QProof.hadamardInvolutionRule_qci_controlled_embedded_context", True⟩

/-- Controlled-SWAP cancellation is a separate multi-qubit rule family.
Its runtime preconditions are structural and cannot be represented by the
single-qubit RuleDescriptor. -/
structure ControlledRuleDescriptor where
  id : RuleId
  version : Nat
  equivalence : EquivalenceKind
  theoremRef : String
  circuitContextTheoremRef : String
  precondition : String

def controlledSwapInvolutionRule : ControlledRuleDescriptor :=
  ⟨.controlledSwapInvolution, 1, .exactOperator,
    "Quosep.QProof.controlledSwapInvolutionRule_sound",
    "Quosep.QProof.controlledSwapInvolutionRule_qci_context",
    "two adjacent controlled-SWAP operations with identical ordered targets and identical ordered positive/negative controls; targets distinct and controls disjoint from both targets"⟩

theorem pauliXRule_sound :
    ExactOperatorEq (Matrix2.mul Matrix2.pauliX Matrix2.pauliX) Matrix2.identity :=
  Matrix2.pauliX_sq

theorem pauliYRule_sound :
    ExactOperatorEq (Matrix2.mul Matrix2.pauliY Matrix2.pauliY) Matrix2.identity :=
  Matrix2.pauliY_sq

theorem pauliZRule_sound :
    ExactOperatorEq (Matrix2.mul Matrix2.pauliZ Matrix2.pauliZ) Matrix2.identity :=
  Matrix2.pauliZ_sq

theorem phaseSAdjointInverseRule_sound :
    ExactOperatorEq (Matrix2.mul Matrix2.phaseS Matrix2.phaseSdg) Matrix2.identity ∧
    ExactOperatorEq (Matrix2.mul Matrix2.phaseSdg Matrix2.phaseS) Matrix2.identity :=
  ⟨Matrix2.phaseS_mul_phaseSdg, Matrix2.phaseSdg_mul_phaseS⟩

theorem phaseSAdjointInverseRule_sound_reverse :
    ExactOperatorEq (Matrix2.mul Matrix2.phaseSdg Matrix2.phaseS) Matrix2.identity :=
  Matrix2.phaseSdg_mul_phaseS

theorem phaseTAdjointInverseRule_sound :
    ExactOperatorEq (Matrix2.mul Matrix2.phaseT Matrix2.phaseTdg) Matrix2.identity ∧
    ExactOperatorEq (Matrix2.mul Matrix2.phaseTdg Matrix2.phaseT) Matrix2.identity :=
  ⟨Matrix2.phaseT_mul_phaseTdg, Matrix2.phaseTdg_mul_phaseT⟩

theorem phaseSSquareZRule_sound :
    ExactOperatorEq (Matrix2.mul Matrix2.phaseS Matrix2.phaseS) Matrix2.pauliZ :=
  Matrix2.phaseS_sq

theorem hadamardInvolutionRule_sound :
    ExactOperatorEq (Matrix2.mul Matrix2.hadamard Matrix2.hadamard) Matrix2.identity :=
  Matrix2.hadamard_sq

/-- Two identical controlled-SWAP operations are exactly the identity. -/
theorem controlledSwapInvolutionRule_sound {n : Nat}
    (left right : Fin n) (controls : List (QciControl n))
    (state : QubitState n) (distinct : left ≠ right)
    (disjoint : ∀ control, control ∈ controls →
      control.1 ≠ left ∧ control.1 ≠ right) :
    applyControlledSWAP left right controls
      (applyControlledSWAP left right controls state) = state :=
  applyControlledSWAP_involution left right controls state distinct disjoint

/-- Controlled-SWAP cancellation is valid at any position in a circuit
sequence, with arbitrary controlled-SWAP operations surrounding the pair. -/
/-- Controlled-SWAP cancellation remains valid under arbitrary preceding
and following quantum-state transformations, not only SWAP-only sequences. -/
theorem controlledSwapInvolutionRule_qci_context {n : Nat}
    (operation : QciControlledSWAPOperation n)
    (before after : QubitState n → QubitState n)
    (initial : QubitState n) :
    after (applyQciControlledSWAPOperation operation
      (applyQciControlledSWAPOperation operation (before initial))) =
    after (before initial) := by
  have pairPreserved :
      applyQciControlledSWAPOperation operation
        (applyQciControlledSWAPOperation operation (before initial)) =
      before initial := by
    simpa [applyQciControlledSWAPOperation] using
      applyControlledSWAP_involution operation.left operation.right
        operation.controls (before initial) operation.distinct operation.disjoint
  exact congrArg after pairPreserved


/-- Pauli X involution is valid in every one-qubit QCI gate context. -/
theorem pauliXRule_qci_context (before after : List QciSingleQubitGate) :
    qciCircuitOperator (before ++ [.X, .X] ++ after) =
      qciCircuitOperator (before ++ [.I] ++ after) := by
  apply qciCircuit_context_rewrite
  simpa [QciSingleQubitGate.operator] using Matrix2.pauliX_sq

/-- Pauli Y involution is valid in every one-qubit QCI gate context. -/
theorem pauliYRule_qci_context (before after : List QciSingleQubitGate) :
    qciCircuitOperator (before ++ [.Y, .Y] ++ after) =
      qciCircuitOperator (before ++ [.I] ++ after) := by
  apply qciCircuit_context_rewrite
  simpa [QciSingleQubitGate.operator] using Matrix2.pauliY_sq

/-- Pauli Z involution is valid in every one-qubit QCI gate context. -/
theorem pauliZRule_qci_context (before after : List QciSingleQubitGate) :
    qciCircuitOperator (before ++ [.Z, .Z] ++ after) =
      qciCircuitOperator (before ++ [.I] ++ after) := by
  apply qciCircuit_context_rewrite
  simpa [QciSingleQubitGate.operator] using Matrix2.pauliZ_sq

/-- S followed by Sdg is valid in every one-qubit QCI gate context. -/
theorem phaseSAdjointInverseRule_qci_context
    (before after : List QciSingleQubitGate) :
    qciCircuitOperator (before ++ [.S, .Sdg] ++ after) =
      qciCircuitOperator (before ++ [.I] ++ after) := by
  apply qciCircuit_context_rewrite
  simpa [QciSingleQubitGate.operator] using Matrix2.phaseSdg_mul_phaseS

/-- Sdg followed by S is valid in every one-qubit QCI gate context. -/
theorem phaseSAdjointInverseRule_qci_context_reverse
    (before after : List QciSingleQubitGate) :
    qciCircuitOperator (before ++ [.Sdg, .S] ++ after) =
      qciCircuitOperator (before ++ [.I] ++ after) := by
  apply qciCircuit_context_rewrite
  simpa [QciSingleQubitGate.operator] using Matrix2.phaseS_mul_phaseSdg

/-- Both T/Tdg inverse orders preserve every one-qubit QCI gate context. -/
theorem phaseTAdjointInverseRule_qci_context_both_orders
    (before after : List QciSingleQubitGate) :
    (qciCircuitOperator (before ++ [.T, .Tdg] ++ after) =
      qciCircuitOperator (before ++ [.I] ++ after)) ∧
    (qciCircuitOperator (before ++ [.Tdg, .T] ++ after) =
      qciCircuitOperator (before ++ [.I] ++ after)) := by
  constructor
  · apply qciCircuit_context_rewrite
    simpa [QciSingleQubitGate.operator] using Matrix2.phaseTdg_mul_phaseT
  · apply qciCircuit_context_rewrite
    simpa [QciSingleQubitGate.operator] using Matrix2.phaseT_mul_phaseTdg

/-- S squared equals Z in every one-qubit QCI gate context. -/
theorem phaseSSquareZRule_qci_context (before after : List QciSingleQubitGate) :
    qciCircuitOperator (before ++ [.S, .S] ++ after) =
      qciCircuitOperator (before ++ [.Z] ++ after) := by
  apply qciCircuit_context_rewrite
  simpa [QciSingleQubitGate.operator] using Matrix2.phaseS_sq

/-- Hadamard involution is valid in every one-qubit QCI gate context. -/
theorem hadamardInvolutionRule_qci_context
    (before after : List QciSingleQubitGate) :
    qciCircuitOperator (before ++ [.H, .H] ++ after) =
      qciCircuitOperator (before ++ [.I] ++ after) := by
  apply qciCircuit_context_rewrite
  simpa [QciSingleQubitGate.operator] using Matrix2.hadamard_sq


/-- Both S/Sdg inverse orders preserve arbitrary one-qubit QCI gate contexts. -/
theorem phaseSAdjointInverseRule_qci_context_both_orders
    (before after : List QciSingleQubitGate) :
    (qciCircuitOperator (before ++ [.S, .Sdg] ++ after) =
      qciCircuitOperator (before ++ [.I] ++ after)) ∧
    (qciCircuitOperator (before ++ [.Sdg, .S] ++ after) =
      qciCircuitOperator (before ++ [.I] ++ after)) :=
  ⟨phaseSAdjointInverseRule_qci_context before after,
   phaseSAdjointInverseRule_qci_context_reverse before after⟩

/-- Pauli X involution preserves arbitrary-width QCI contexts. -/
theorem pauliXRule_qci_embedded_context {n : Nat} (qubit : Fin n)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    applyQciEmbeddedSequence
      (before ++ [⟨qubit, .X⟩, ⟨qubit, .X⟩] ++ after) initial =
    applyQciEmbeddedSequence
      (before ++ [⟨qubit, .I⟩] ++ after) initial := by
  exact qciEmbeddedPair_context_rewrite qubit .X .X .I
    (by simpa [QciSingleQubitGate.operator] using Matrix2.pauliX_sq)
    before after initial

/-- Pauli Y involution preserves arbitrary-width QCI contexts. -/
theorem pauliYRule_qci_embedded_context {n : Nat} (qubit : Fin n)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    applyQciEmbeddedSequence
      (before ++ [⟨qubit, .Y⟩, ⟨qubit, .Y⟩] ++ after) initial =
    applyQciEmbeddedSequence
      (before ++ [⟨qubit, .I⟩] ++ after) initial := by
  exact qciEmbeddedPair_context_rewrite qubit .Y .Y .I
    (by simpa [QciSingleQubitGate.operator] using Matrix2.pauliY_sq)
    before after initial

/-- Pauli Z involution preserves arbitrary-width QCI contexts. -/
theorem pauliZRule_qci_embedded_context {n : Nat} (qubit : Fin n)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    applyQciEmbeddedSequence
      (before ++ [⟨qubit, .Z⟩, ⟨qubit, .Z⟩] ++ after) initial =
    applyQciEmbeddedSequence
      (before ++ [⟨qubit, .I⟩] ++ after) initial := by
  exact qciEmbeddedPair_context_rewrite qubit .Z .Z .I
    (by simpa [QciSingleQubitGate.operator] using Matrix2.pauliZ_sq)
    before after initial

/-- Both S/Sdg inverse orders preserve arbitrary-width QCI contexts. -/
theorem phaseSAdjointInverseRule_qci_embedded_context_both_orders
    {n : Nat} (qubit : Fin n) (before after : QubitState n → QubitState n)
    (initial : QubitState n) :
    (applyQciEmbeddedSequence
      (before ++ [⟨qubit, .S⟩, ⟨qubit, .Sdg⟩] ++ after) initial =
      applyQciEmbeddedSequence
        (before ++ [⟨qubit, .I⟩] ++ after) initial) ∧
    (applyQciEmbeddedSequence
      (before ++ [⟨qubit, .Sdg⟩, ⟨qubit, .S⟩] ++ after) initial =
      applyQciEmbeddedSequence
        (before ++ [⟨qubit, .I⟩] ++ after) initial) := by
  constructor
  · exact qciEmbeddedPair_context_rewrite qubit .S .Sdg .I
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseSdg_mul_phaseS)
      before after initial
  · exact qciEmbeddedPair_context_rewrite qubit .Sdg .S .I
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseS_mul_phaseSdg)
      before after initial

/-- Both T/Tdg inverse orders preserve arbitrary-width QCI contexts. -/
theorem phaseTAdjointInverseRule_qci_embedded_context_both_orders
    {n : Nat} (qubit : Fin n) (before after : QubitState n → QubitState n)
    (initial : QubitState n) :
    (applyQciEmbeddedSequence
      (before ++ [⟨qubit, .T⟩, ⟨qubit, .Tdg⟩] ++ after) initial =
      applyQciEmbeddedSequence (before ++ [⟨qubit, .I⟩] ++ after) initial) ∧
    (applyQciEmbeddedSequence
      (before ++ [⟨qubit, .Tdg⟩, ⟨qubit, .T⟩] ++ after) initial =
      applyQciEmbeddedSequence (before ++ [⟨qubit, .I⟩] ++ after) initial) := by
  constructor
  · exact qciEmbeddedPair_context_rewrite qubit .T .Tdg .I
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseTdg_mul_phaseT)
      before after initial
  · exact qciEmbeddedPair_context_rewrite qubit .Tdg .T .I
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseT_mul_phaseTdg)
      before after initial

/-- S squared equals Z in arbitrary-width QCI contexts. -/
theorem phaseSSquareZRule_qci_embedded_context {n : Nat} (qubit : Fin n)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    applyQciEmbeddedSequence
      (before ++ [⟨qubit, .S⟩, ⟨qubit, .S⟩] ++ after) initial =
    applyQciEmbeddedSequence
      (before ++ [⟨qubit, .Z⟩] ++ after) initial := by
  exact qciEmbeddedPair_context_rewrite qubit .S .S .Z
    (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseS_sq)
    before after initial

/-- Hadamard involution preserves arbitrary-width QCI contexts. -/
theorem hadamardInvolutionRule_qci_embedded_context {n : Nat} (qubit : Fin n)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    applyQciEmbeddedSequence
      (before ++ [⟨qubit, .H⟩, ⟨qubit, .H⟩] ++ after) initial =
    applyQciEmbeddedSequence
      (before ++ [⟨qubit, .I⟩] ++ after) initial := by
  exact qciEmbeddedPair_context_rewrite qubit .H .H .I
    (by simpa [QciSingleQubitGate.operator] using Matrix2.hadamard_sq)
    before after initial


/-- Pauli X involution preserves arbitrary-width contexts with identical,
target-disjoint positive or negative controls. -/
theorem pauliXRule_qci_controlled_embedded_context {n : Nat}
    (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    applyQciControlledSequence
      (before ++ [⟨qubit, .X, controls⟩, ⟨qubit, .X, controls⟩] ++ after) initial =
    applyQciControlledSequence
      (before ++ [⟨qubit, .I, controls⟩] ++ after) initial := by
  exact qciControlledPair_context_rewrite qubit controls .X .X .I disjoint
    (by simpa [QciSingleQubitGate.operator] using Matrix2.pauliX_sq)
    before after initial

/-- Pauli Y involution preserves arbitrary-width contexts with identical,
target-disjoint positive or negative controls. -/
theorem pauliYRule_qci_controlled_embedded_context {n : Nat}
    (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    applyQciControlledSequence
      (before ++ [⟨qubit, .Y, controls⟩, ⟨qubit, .Y, controls⟩] ++ after) initial =
    applyQciControlledSequence
      (before ++ [⟨qubit, .I, controls⟩] ++ after) initial := by
  exact qciControlledPair_context_rewrite qubit controls .Y .Y .I disjoint
    (by simpa [QciSingleQubitGate.operator] using Matrix2.pauliY_sq)
    before after initial

/-- Pauli Z involution preserves arbitrary-width contexts with identical,
target-disjoint positive or negative controls. -/
theorem pauliZRule_qci_controlled_embedded_context {n : Nat}
    (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    applyQciControlledSequence
      (before ++ [⟨qubit, .Z, controls⟩, ⟨qubit, .Z, controls⟩] ++ after) initial =
    applyQciControlledSequence
      (before ++ [⟨qubit, .I, controls⟩] ++ after) initial := by
  exact qciControlledPair_context_rewrite qubit controls .Z .Z .I disjoint
    (by simpa [QciSingleQubitGate.operator] using Matrix2.pauliZ_sq)
    before after initial

/-- Both S/Sdg inverse orders preserve arbitrary-width contexts with identical,
target-disjoint positive or negative controls. -/
theorem phaseSAdjointInverseRule_qci_controlled_embedded_context_both_orders
    {n : Nat} (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    (applyQciControlledSequence
      (before ++ [⟨qubit, .S, controls⟩, ⟨qubit, .Sdg, controls⟩] ++ after) initial =
      applyQciControlledSequence
        (before ++ [⟨qubit, .I, controls⟩] ++ after) initial) ∧
    (applyQciControlledSequence
      (before ++ [⟨qubit, .Sdg, controls⟩, ⟨qubit, .S, controls⟩] ++ after) initial =
      applyQciControlledSequence
        (before ++ [⟨qubit, .I, controls⟩] ++ after) initial) := by
  constructor
  · exact qciControlledPair_context_rewrite qubit controls .S .Sdg .I disjoint
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseSdg_mul_phaseS)
      before after initial
  · exact qciControlledPair_context_rewrite qubit controls .Sdg .S .I disjoint
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseS_mul_phaseSdg)
      before after initial

/-- Both T/Tdg inverse orders preserve arbitrary-width contexts with identical,
target-disjoint positive or negative controls. -/
theorem phaseTAdjointInverseRule_qci_controlled_embedded_context_both_orders
    {n : Nat} (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    (applyQciControlledSequence
      (before ++ [⟨qubit, .T, controls⟩, ⟨qubit, .Tdg, controls⟩] ++ after) initial =
      applyQciControlledSequence
        (before ++ [⟨qubit, .I, controls⟩] ++ after) initial) ∧
    (applyQciControlledSequence
      (before ++ [⟨qubit, .Tdg, controls⟩, ⟨qubit, .T, controls⟩] ++ after) initial =
      applyQciControlledSequence
        (before ++ [⟨qubit, .I, controls⟩] ++ after) initial) := by
  constructor
  · exact qciControlledPair_context_rewrite qubit controls .T .Tdg .I disjoint
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseTdg_mul_phaseT)
      before after initial
  · exact qciControlledPair_context_rewrite qubit controls .Tdg .T .I disjoint
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseT_mul_phaseTdg)
      before after initial

/-- S squared equals Z in arbitrary-width contexts with identical,
target-disjoint positive or negative controls. -/
theorem phaseSSquareZRule_qci_controlled_embedded_context {n : Nat}
    (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    applyQciControlledSequence
      (before ++ [⟨qubit, .S, controls⟩, ⟨qubit, .S, controls⟩] ++ after) initial =
    applyQciControlledSequence
      (before ++ [⟨qubit, .Z, controls⟩] ++ after) initial := by
  exact qciControlledPair_context_rewrite qubit controls .S .S .Z disjoint
    (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseS_sq)
    before after initial

/-- Hadamard involution preserves arbitrary-width contexts with identical,
target-disjoint positive or negative controls. -/
theorem hadamardInvolutionRule_qci_controlled_embedded_context {n : Nat}
    (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    applyQciControlledSequence
      (before ++ [⟨qubit, .H, controls⟩, ⟨qubit, .H, controls⟩] ++ after) initial =
    applyQciControlledSequence
      (before ++ [⟨qubit, .I, controls⟩] ++ after) initial := by
  exact qciControlledPair_context_rewrite qubit controls .H .H .I disjoint
    (by simpa [QciSingleQubitGate.operator] using Matrix2.hadamard_sq)
    before after initial

/-- The complete v1 catalog, in stable presentation order. -/
def ruleDescriptors : List RuleDescriptor :=
  [pauliXRule, pauliYRule, pauliZRule, phaseSAdjointInverseRule,
   phaseTAdjointInverseRule, phaseSSquareZRule, hadamardInvolutionRule]

end Quosep.QProof

