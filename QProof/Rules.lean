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
  | czInvolution
  | swapInvolution
  | rotationXInverse
  | rotationYInverse
  | rotationZInverse
  | rotationZCompose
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
  | .czInvolution => "cz.involution"
  | .swapInvolution => "swap.involution"
  | .rotationXInverse => "rotation.rx.inverse"
  | .rotationYInverse => "rotation.ry.inverse"
  | .rotationZInverse => "rotation.rz.inverse"
  | .rotationZCompose => "rotation.rz.compose"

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

def rotationXInverseRule : RuleDescriptor :=
  ⟨.rotationXInverse, 1, .exactOperator,
    "Quosep.QProof.rotationXInverseRule_sound_both_orders",
    "Quosep.QProof.rotationXInverseRule_qci_context_both_orders",
    "Quosep.QProof.rotationXInverseRule_qci_context_both_orders", True⟩

def rotationYInverseRule : RuleDescriptor :=
  ⟨.rotationYInverse, 1, .exactOperator,
    "Quosep.QProof.rotationYInverseRule_sound_both_orders",
    "Quosep.QProof.rotationYInverseRule_qci_context_both_orders",
    "Quosep.QProof.rotationYInverseRule_qci_context_both_orders", True⟩

def rotationZInverseRule : RuleDescriptor :=
  ⟨.rotationZInverse, 1, .exactOperator,
    "Quosep.QProof.rotationZInverseRule_sound_both_orders",
    "Quosep.QProof.rotationZInverseRule_qci_context_both_orders",
    "Quosep.QProof.rotationZInverseRule_qci_context_both_orders", True⟩

/-- Parameterized rules carry symbolic parameter relationships and
therefore do not fit the fixed two-symbol pattern table. -/
structure ParameterizedRuleDescriptor where
  id : RuleId
  version : Nat
  equivalence : EquivalenceKind
  theoremRef : String
  circuitContextTheoremRef : String
  precondition : String

def rotationZCompositionRule : ParameterizedRuleDescriptor :=
  ⟨.rotationZCompose, 1, .exactOperator,
    "Quosep.QProof.rotationZComposeRule_sound",
    "Quosep.QProof.rotationZComposeRule_qci_context",
    "adjacent Rz gates on the same target with identical ordered controls; replace angles a and b with a+b"⟩

/-- CZ and SWAP are multi-qubit rules with structural target
preconditions, so they are kept separate from single-qubit patterns. -/
structure MultiQubitRuleDescriptor where
  id : RuleId
  version : Nat
  equivalence : EquivalenceKind
  theoremRef : String
  circuitContextTheoremRef : String
  precondition : String

def czInvolutionRule : MultiQubitRuleDescriptor :=
  ⟨.czInvolution, 1, .exactOperator,
    "Quosep.QProof.czInvolutionRule_sound",
    "Quosep.QProof.czInvolutionRule_qci_context",
    "two adjacent CZ operations with the same ordered pair of distinct targets"⟩

def swapInvolutionRule : MultiQubitRuleDescriptor :=
  ⟨.swapInvolution, 1, .exactOperator,
    "Quosep.QProof.swapInvolutionRule_sound",
    "Quosep.QProof.swapInvolutionRule_qci_context",
    "two adjacent SWAP operations with the same ordered pair of distinct targets"⟩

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

/-- Two consecutive Rz operations compose by exact real-angle addition. -/
theorem rotationZComposeRule_sound (left right : ℝ) :
    ExactOperatorEq
      (Matrix2.mul (Matrix2.rotationZ right) (Matrix2.rotationZ left))
      (Matrix2.rotationZ (left + right)) := by
  simpa [ExactOperatorEq, add_comm] using Matrix2.rotationZ_add right left

/-- Rz composition is valid under arbitrary surrounding QCI state transformations. -/
theorem rotationZComposeRule_qci_context {n : Nat}
    (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (left right : ℝ) (before after : QubitState n → QubitState n)
    (initial : QubitState n) :
    after (applyControlledEmbedded (Matrix2.rotationZ right) qubit controls
      (applyControlledEmbedded (Matrix2.rotationZ left) qubit controls
        (before initial))) =
    after (applyControlledEmbedded (Matrix2.rotationZ (left + right))
      qubit controls (before initial)) := by
  rw [applyControlledEmbedded_mul (Matrix2.rotationZ right)
    (Matrix2.rotationZ left) qubit controls (before initial) disjoint]
  rw [Matrix2.rotationZ_add]
  simpa [add_comm]

/-- CZ is an exact involution. -/
theorem czInvolutionRule_sound {n : Nat} (left right : Fin n)
    (state : QubitState n) :
    applyCZ left right (applyCZ left right state) = state :=
  applyCZ_involution left right state

/-- SWAP is an exact involution for distinct targets. -/
theorem swapInvolutionRule_sound {n : Nat} (left right : Fin n)
    (state : QubitState n) (distinct : left ≠ right) :
    applySWAP left right (applySWAP left right state) = state :=
  applySWAP_involution left right state distinct

/-- CZ pair cancellation is valid in every surrounding circuit context. -/
theorem czInvolutionRule_qci_context {n : Nat}
    (left right : Fin n) (distinct : left ≠ right)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    after (applyCZ left right (applyCZ left right (before initial))) =
      after (before initial) := by
  simpa [QciTwoQubitGate.apply] using
    qciTwoQubitInvolution_context QciTwoQubitGate.Cz left right distinct
      before after initial

/-- SWAP pair cancellation is valid in every surrounding circuit context. -/
theorem swapInvolutionRule_qci_context {n : Nat}
    (left right : Fin n) (distinct : left ≠ right)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    after (applySWAP left right (applySWAP left right (before initial))) =
      after (before initial) := by
  simpa [QciTwoQubitGate.apply] using
    qciTwoQubitInvolution_context QciTwoQubitGate.Swap left right distinct
      before after initial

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

/-- Rx(theta) followed by Rx(-theta) is exactly the identity operator. -/
theorem rotationXInverseRule_sound_both_orders (angle : ℝ) :
    (ExactOperatorEq
      (Matrix2.mul (Matrix2.rotationX (-angle)) (Matrix2.rotationX angle))
      Matrix2.identity) ∧
    (ExactOperatorEq
      (Matrix2.mul (Matrix2.rotationX angle) (Matrix2.rotationX (-angle)))
      Matrix2.identity) :=
  ⟨Matrix2.rotationX_neg_mul angle, Matrix2.rotationX_mul_neg angle⟩

/-- Ry(theta) followed by Ry(-theta) is exactly the identity operator. -/
theorem rotationYInverseRule_sound_both_orders (angle : ℝ) :
    (ExactOperatorEq
      (Matrix2.mul (Matrix2.rotationY (-angle)) (Matrix2.rotationY angle))
      Matrix2.identity) ∧
    (ExactOperatorEq
      (Matrix2.mul (Matrix2.rotationY angle) (Matrix2.rotationY (-angle)))
      Matrix2.identity) :=
  ⟨Matrix2.rotationY_neg_mul angle, Matrix2.rotationY_mul_neg angle⟩

/-- Rz(theta) followed by Rz(-theta) is exactly the identity operator. -/
theorem rotationZInverseRule_sound_both_orders (angle : ℝ) :
    (ExactOperatorEq
      (Matrix2.mul (Matrix2.rotationZ (-angle)) (Matrix2.rotationZ angle))
      Matrix2.identity) ∧
    (ExactOperatorEq
      (Matrix2.mul (Matrix2.rotationZ angle) (Matrix2.rotationZ (-angle)))
      Matrix2.identity) :=
  ⟨Matrix2.rotationZ_neg_mul angle, Matrix2.rotationZ_mul_neg angle⟩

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

/-- Pauli X involution preserves every arbitrary quantum-state context. -/
theorem pauliXRule_qci_embedded_context {n : Nat} (qubit : Fin n)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    after (applyEmbedded QciSingleQubitGate.X.operator qubit
      (applyEmbedded QciSingleQubitGate.X.operator qubit (before initial))) =
    after (applyEmbedded QciSingleQubitGate.I.operator qubit (before initial)) := by
  exact qciEmbeddedPair_context_rewrite qubit .X .X .I
    (by simpa [QciSingleQubitGate.operator] using Matrix2.pauliX_sq)
    before after initial

/-- Pauli Y involution preserves every arbitrary quantum-state context. -/
theorem pauliYRule_qci_embedded_context {n : Nat} (qubit : Fin n)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    after (applyEmbedded QciSingleQubitGate.Y.operator qubit
      (applyEmbedded QciSingleQubitGate.Y.operator qubit (before initial))) =
    after (applyEmbedded QciSingleQubitGate.I.operator qubit (before initial)) := by
  exact qciEmbeddedPair_context_rewrite qubit .Y .Y .I
    (by simpa [QciSingleQubitGate.operator] using Matrix2.pauliY_sq)
    before after initial

/-- Pauli Z involution preserves every arbitrary quantum-state context. -/
theorem pauliZRule_qci_embedded_context {n : Nat} (qubit : Fin n)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    after (applyEmbedded QciSingleQubitGate.Z.operator qubit
      (applyEmbedded QciSingleQubitGate.Z.operator qubit (before initial))) =
    after (applyEmbedded QciSingleQubitGate.I.operator qubit (before initial)) := by
  exact qciEmbeddedPair_context_rewrite qubit .Z .Z .I
    (by simpa [QciSingleQubitGate.operator] using Matrix2.pauliZ_sq)
    before after initial

/-- Both S/Sdg inverse orders preserve every arbitrary quantum-state context. -/
theorem phaseSAdjointInverseRule_qci_embedded_context_both_orders
    {n : Nat} (qubit : Fin n)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    (after (applyEmbedded QciSingleQubitGate.Sdg.operator qubit
      (applyEmbedded QciSingleQubitGate.S.operator qubit (before initial))) = after (applyEmbedded QciSingleQubitGate.I.operator qubit (before initial))) ∧
    (after (applyEmbedded QciSingleQubitGate.S.operator qubit
      (applyEmbedded QciSingleQubitGate.Sdg.operator qubit (before initial))) = after (applyEmbedded QciSingleQubitGate.I.operator qubit (before initial))) := by
  constructor
  · exact qciEmbeddedPair_context_rewrite qubit .S .Sdg .I
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseSdg_mul_phaseS)
      before after initial
  · exact qciEmbeddedPair_context_rewrite qubit .Sdg .S .I
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseS_mul_phaseSdg)
      before after initial

/-- Both T/Tdg inverse orders preserve every arbitrary quantum-state context. -/
theorem phaseTAdjointInverseRule_qci_embedded_context_both_orders
    {n : Nat} (qubit : Fin n)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    (after (applyEmbedded QciSingleQubitGate.Tdg.operator qubit
      (applyEmbedded QciSingleQubitGate.T.operator qubit (before initial))) = after (applyEmbedded QciSingleQubitGate.I.operator qubit (before initial))) ∧
    (after (applyEmbedded QciSingleQubitGate.T.operator qubit
      (applyEmbedded QciSingleQubitGate.Tdg.operator qubit (before initial))) = after (applyEmbedded QciSingleQubitGate.I.operator qubit (before initial))) := by
  constructor
  · exact qciEmbeddedPair_context_rewrite qubit .T .Tdg .I
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseTdg_mul_phaseT)
      before after initial
  · exact qciEmbeddedPair_context_rewrite qubit .Tdg .T .I
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseT_mul_phaseTdg)
      before after initial

/-- S squared equals Z in every arbitrary quantum-state context. -/
theorem phaseSSquareZRule_qci_embedded_context {n : Nat} (qubit : Fin n)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    after (applyEmbedded QciSingleQubitGate.S.operator qubit
      (applyEmbedded QciSingleQubitGate.S.operator qubit (before initial))) =
    after (applyEmbedded QciSingleQubitGate.Z.operator qubit (before initial)) := by
  have pairPreserved :
      applyEmbedded QciSingleQubitGate.S.operator qubit
        (applyEmbedded QciSingleQubitGate.S.operator qubit (before initial)) =
      applyEmbedded QciSingleQubitGate.Z.operator qubit (before initial) := by
    exact qciEmbeddedPair_context_rewrite qubit .S .S .Z
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseS_sq)
      (fun state => state) (fun state => state) (before initial)
  exact congrArg after pairPreserved

/-- Hadamard involution preserves every arbitrary quantum-state context. -/
theorem hadamardInvolutionRule_qci_embedded_context {n : Nat} (qubit : Fin n)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    after (applyEmbedded QciSingleQubitGate.H.operator qubit
      (applyEmbedded QciSingleQubitGate.H.operator qubit (before initial))) =
    after (applyEmbedded QciSingleQubitGate.I.operator qubit (before initial)) := by
  exact qciEmbeddedPair_context_rewrite qubit .H .H .I
    (by simpa [QciSingleQubitGate.operator] using Matrix2.hadamard_sq)
    before after initial

/-- Pauli X involution preserves arbitrary contexts with identical controls. -/
theorem pauliXRule_qci_controlled_embedded_context {n : Nat}
    (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    after (applyControlledEmbedded QciSingleQubitGate.X.operator qubit controls
      (applyControlledEmbedded QciSingleQubitGate.X.operator qubit controls (before initial))) =
    after (applyControlledEmbedded QciSingleQubitGate.I.operator qubit controls (before initial)) := by
  exact qciControlledPair_context_rewrite qubit controls .X .X .I disjoint
    (by simpa [QciSingleQubitGate.operator] using Matrix2.pauliX_sq)
    before after initial

/-- Pauli Y involution preserves arbitrary contexts with identical controls. -/
theorem pauliYRule_qci_controlled_embedded_context {n : Nat}
    (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    after (applyControlledEmbedded QciSingleQubitGate.Y.operator qubit controls
      (applyControlledEmbedded QciSingleQubitGate.Y.operator qubit controls (before initial))) =
    after (applyControlledEmbedded QciSingleQubitGate.I.operator qubit controls (before initial)) := by
  exact qciControlledPair_context_rewrite qubit controls .Y .Y .I disjoint
    (by simpa [QciSingleQubitGate.operator] using Matrix2.pauliY_sq)
    before after initial

/-- Pauli Z involution preserves arbitrary contexts with identical controls. -/
theorem pauliZRule_qci_controlled_embedded_context {n : Nat}
    (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    after (applyControlledEmbedded QciSingleQubitGate.Z.operator qubit controls
      (applyControlledEmbedded QciSingleQubitGate.Z.operator qubit controls (before initial))) =
    after (applyControlledEmbedded QciSingleQubitGate.I.operator qubit controls (before initial)) := by
  exact qciControlledPair_context_rewrite qubit controls .Z .Z .I disjoint
    (by simpa [QciSingleQubitGate.operator] using Matrix2.pauliZ_sq)
    before after initial

/-- Both S/Sdg inverse orders preserve arbitrary contexts with identical controls. -/
theorem phaseSAdjointInverseRule_qci_controlled_embedded_context_both_orders
    {n : Nat} (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    (after (applyControlledEmbedded QciSingleQubitGate.Sdg.operator qubit controls
      (applyControlledEmbedded QciSingleQubitGate.S.operator qubit controls (before initial))) =
      after (applyControlledEmbedded QciSingleQubitGate.I.operator qubit controls (before initial))) ∧
    (after (applyControlledEmbedded QciSingleQubitGate.S.operator qubit controls
      (applyControlledEmbedded QciSingleQubitGate.Sdg.operator qubit controls (before initial))) =
      after (applyControlledEmbedded QciSingleQubitGate.I.operator qubit controls (before initial))) := by
  constructor
  · exact qciControlledPair_context_rewrite qubit controls .S .Sdg .I disjoint
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseSdg_mul_phaseS)
      before after initial
  · exact qciControlledPair_context_rewrite qubit controls .Sdg .S .I disjoint
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseS_mul_phaseSdg)
      before after initial

/-- Both T/Tdg inverse orders preserve arbitrary contexts with identical controls. -/
theorem phaseTAdjointInverseRule_qci_controlled_embedded_context_both_orders
    {n : Nat} (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    (after (applyControlledEmbedded QciSingleQubitGate.Tdg.operator qubit controls
      (applyControlledEmbedded QciSingleQubitGate.T.operator qubit controls (before initial))) =
      after (applyControlledEmbedded QciSingleQubitGate.I.operator qubit controls (before initial))) ∧
    (after (applyControlledEmbedded QciSingleQubitGate.T.operator qubit controls
      (applyControlledEmbedded QciSingleQubitGate.Tdg.operator qubit controls (before initial))) =
      after (applyControlledEmbedded QciSingleQubitGate.I.operator qubit controls (before initial))) := by
  constructor
  · exact qciControlledPair_context_rewrite qubit controls .T .Tdg .I disjoint
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseTdg_mul_phaseT)
      before after initial
  · exact qciControlledPair_context_rewrite qubit controls .Tdg .T .I disjoint
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseT_mul_phaseTdg)
      before after initial

/-- S squared equals Z in arbitrary contexts with identical controls. -/
theorem phaseSSquareZRule_qci_controlled_embedded_context {n : Nat}
    (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    after (applyControlledEmbedded QciSingleQubitGate.S.operator qubit controls
      (applyControlledEmbedded QciSingleQubitGate.S.operator qubit controls (before initial))) =
    after (applyControlledEmbedded QciSingleQubitGate.Z.operator qubit controls (before initial)) := by
  have pairPreserved :
      applyControlledEmbedded QciSingleQubitGate.S.operator qubit controls
        (applyControlledEmbedded QciSingleQubitGate.S.operator qubit controls (before initial)) =
      applyControlledEmbedded QciSingleQubitGate.Z.operator qubit controls (before initial) := by
    exact qciControlledPair_context_rewrite qubit controls .S .S .Z disjoint
      (by simpa [QciSingleQubitGate.operator] using Matrix2.phaseS_sq)
      (fun state => state) (fun state => state) (before initial)
  exact congrArg after pairPreserved

/-- Hadamard involution preserves arbitrary contexts with identical controls. -/
theorem hadamardInvolutionRule_qci_controlled_embedded_context {n : Nat}
    (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (before after : QubitState n → QubitState n) (initial : QubitState n) :
    after (applyControlledEmbedded QciSingleQubitGate.H.operator qubit controls
      (applyControlledEmbedded QciSingleQubitGate.H.operator qubit controls (before initial))) =
    after (applyControlledEmbedded QciSingleQubitGate.I.operator qubit controls (before initial)) := by
  exact qciControlledPair_context_rewrite qubit controls .H .H .I disjoint
    (by simpa [QciSingleQubitGate.operator] using Matrix2.hadamard_sq)
    before after initial


/-- Both Rx inverse orders preserve arbitrary contexts with identical controls. -/
theorem rotationXInverseRule_qci_context_both_orders {n : Nat}
    (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (angle : ℝ) (before after : QubitState n → QubitState n)
    (initial : QubitState n) :
    (after (applyControlledEmbedded (Matrix2.rotationX (-angle)) qubit controls
      (applyControlledEmbedded (Matrix2.rotationX angle) qubit controls (before initial))) =
      after (applyControlledEmbedded Matrix2.identity qubit controls (before initial))) ∧
    (after (applyControlledEmbedded (Matrix2.rotationX angle) qubit controls
      (applyControlledEmbedded (Matrix2.rotationX (-angle)) qubit controls (before initial))) =
      after (applyControlledEmbedded Matrix2.identity qubit controls (before initial))) :=
  ⟨qciRotationInversePair_context .Rx qubit controls disjoint angle before after initial,
   qciRotationInversePair_context_reverse .Rx qubit controls disjoint angle before after initial⟩

/-- Both Ry inverse orders preserve arbitrary contexts with identical controls. -/
theorem rotationYInverseRule_qci_context_both_orders {n : Nat}
    (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (angle : ℝ) (before after : QubitState n → QubitState n)
    (initial : QubitState n) :
    (after (applyControlledEmbedded (Matrix2.rotationY (-angle)) qubit controls
      (applyControlledEmbedded (Matrix2.rotationY angle) qubit controls (before initial))) =
      after (applyControlledEmbedded Matrix2.identity qubit controls (before initial))) ∧
    (after (applyControlledEmbedded (Matrix2.rotationY angle) qubit controls
      (applyControlledEmbedded (Matrix2.rotationY (-angle)) qubit controls (before initial))) =
      after (applyControlledEmbedded Matrix2.identity qubit controls (before initial))) :=
  ⟨qciRotationInversePair_context .Ry qubit controls disjoint angle before after initial,
   qciRotationInversePair_context_reverse .Ry qubit controls disjoint angle before after initial⟩

/-- Both Rz inverse orders preserve arbitrary contexts with identical controls. -/
theorem rotationZInverseRule_qci_context_both_orders {n : Nat}
    (qubit : Fin n) (controls : List (QciControl n))
    (disjoint : ∀ control, control ∈ controls → control.1 ≠ qubit)
    (angle : ℝ) (before after : QubitState n → QubitState n)
    (initial : QubitState n) :
    (after (applyControlledEmbedded (Matrix2.rotationZ (-angle)) qubit controls
      (applyControlledEmbedded (Matrix2.rotationZ angle) qubit controls (before initial))) =
      after (applyControlledEmbedded Matrix2.identity qubit controls (before initial))) ∧
    (after (applyControlledEmbedded (Matrix2.rotationZ angle) qubit controls
      (applyControlledEmbedded (Matrix2.rotationZ (-angle)) qubit controls (before initial))) =
      after (applyControlledEmbedded Matrix2.identity qubit controls (before initial))) :=
  ⟨qciRotationInversePair_context .Rz qubit controls disjoint angle before after initial,
   qciRotationInversePair_context_reverse .Rz qubit controls disjoint angle before after initial⟩

def ruleDescriptors : List RuleDescriptor :=
  [pauliXRule, pauliYRule, pauliZRule, phaseSAdjointInverseRule,
   phaseTAdjointInverseRule, phaseSSquareZRule, hadamardInvolutionRule, rotationXInverseRule, rotationYInverseRule, rotationZInverseRule]

end Quosep.QProof

