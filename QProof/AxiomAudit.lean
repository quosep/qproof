import QProof.Rules
import QProof.MultiQubit

/-!
This module intentionally prints the axioms used by the public theorem set in the current QProof release.
Review this output when changing imports, tactics, or the Lean toolchain.
The CI action additionally enforces the project's allowed axiom set.
-/

#print axioms Quosep.QProof.pauliXRule_sound
#print axioms Quosep.QProof.pauliYRule_sound
#print axioms Quosep.QProof.pauliZRule_sound
#print axioms Quosep.QProof.phaseSAdjointInverseRule_sound
#print axioms Quosep.QProof.phaseTAdjointInverseRule_sound
#print axioms Quosep.QProof.phaseSAdjointInverseRule_sound_reverse
#print axioms Quosep.QProof.phaseSSquareZRule_sound
#print axioms Quosep.QProof.hadamardInvolutionRule_sound
#print axioms Quosep.QProof.exact_operator_equality_implies_global_phase
#print axioms Quosep.QProof.exact_operator_equality_implies_single_qubit_context
#print axioms Quosep.QProof.negative_identity_is_global_phase_equivalent
#print axioms Quosep.QProof.negative_identity_is_not_exactly_equal

#print axioms Quosep.QProof.pauliXRule_qci_context
#print axioms Quosep.QProof.pauliYRule_qci_context
#print axioms Quosep.QProof.pauliZRule_qci_context
#print axioms Quosep.QProof.phaseSAdjointInverseRule_qci_context
#print axioms Quosep.QProof.phaseSAdjointInverseRule_qci_context_reverse
#print axioms Quosep.QProof.phaseSAdjointInverseRule_qci_context_both_orders
#print axioms Quosep.QProof.phaseTAdjointInverseRule_qci_context_both_orders
#print axioms Quosep.QProof.phaseSSquareZRule_qci_context
#print axioms Quosep.QProof.hadamardInvolutionRule_qci_context

#print axioms Quosep.QProof.applyEmbedded_matrix_congr
#print axioms Quosep.QProof.applyEmbedded_identity
#print axioms Quosep.QProof.applyEmbeddedSequence_append
#print axioms Quosep.QProof.applyEmbeddedSequence_context_rewrite
#print axioms Quosep.QProof.updateQubit_self
#print axioms Quosep.QProof.updateQubit_update
#print axioms Quosep.QProof.applyEmbedded_mul
#print axioms Quosep.QProof.qciEmbeddedPair_context_rewrite
#print axioms Quosep.QProof.pauliXRule_qci_embedded_context
#print axioms Quosep.QProof.pauliYRule_qci_embedded_context
#print axioms Quosep.QProof.pauliZRule_qci_embedded_context
#print axioms Quosep.QProof.phaseSAdjointInverseRule_qci_embedded_context_both_orders
#print axioms Quosep.QProof.phaseTAdjointInverseRule_qci_embedded_context_both_orders
#print axioms Quosep.QProof.phaseSSquareZRule_qci_embedded_context
#print axioms Quosep.QProof.hadamardInvolutionRule_qci_embedded_context

#print axioms Quosep.QProof.pauliXRule_qci_controlled_embedded_context
#print axioms Quosep.QProof.pauliYRule_qci_controlled_embedded_context
#print axioms Quosep.QProof.pauliZRule_qci_controlled_embedded_context
#print axioms Quosep.QProof.phaseSAdjointInverseRule_qci_controlled_embedded_context_both_orders
#print axioms Quosep.QProof.phaseTAdjointInverseRule_qci_controlled_embedded_context_both_orders
#print axioms Quosep.QProof.phaseSSquareZRule_qci_controlled_embedded_context
#print axioms Quosep.QProof.hadamardInvolutionRule_qci_controlled_embedded_context

#print axioms Quosep.QProof.swapQubitBasis_involution
#print axioms Quosep.QProof.applyCZ_involution
#print axioms Quosep.QProof.applySWAP_involution
#print axioms Quosep.QProof.QciTwoQubitGate.apply_involution

#print axioms Quosep.QProof.controlsMatch_swapQubitBasis
#print axioms Quosep.QProof.applyControlledSWAP_involution
#print axioms Quosep.QProof.qciControlledSWAP_pair_cancellation_context
#print axioms Quosep.QProof.czInvolutionRule_sound
#print axioms Quosep.QProof.czInvolutionRule_qci_context
#print axioms Quosep.QProof.swapInvolutionRule_sound
#print axioms Quosep.QProof.swapInvolutionRule_qci_context
#print axioms Quosep.QProof.qciTwoQubitInvolution_context
#print axioms Quosep.QProof.controlledSwapInvolutionRule_sound
#print axioms Quosep.QProof.controlledSwapInvolutionRule_qci_context

#print axioms Quosep.QProof.Matrix2.rotationX_neg_mul
#print axioms Quosep.QProof.Matrix2.rotationX_mul_neg
#print axioms Quosep.QProof.Matrix2.rotationY_neg_mul
#print axioms Quosep.QProof.Matrix2.rotationY_mul_neg
#print axioms Quosep.QProof.Matrix2.rotationZ_neg_mul
#print axioms Quosep.QProof.Matrix2.rotationZ_mul_neg
#print axioms Quosep.QProof.QciRotationAxis.inverse_operator
#print axioms Quosep.QProof.QciRotationAxis.inverse_operator_reverse
#print axioms Quosep.QProof.qciRotationInversePair_context
#print axioms Quosep.QProof.qciRotationInversePair_context_reverse
#print axioms Quosep.QProof.rotationXInverseRule_sound_both_orders
#print axioms Quosep.QProof.rotationYInverseRule_sound_both_orders
#print axioms Quosep.QProof.rotationZInverseRule_sound_both_orders
#print axioms Quosep.QProof.rotationXInverseRule_qci_context_both_orders
#print axioms Quosep.QProof.rotationYInverseRule_qci_context_both_orders
#print axioms Quosep.QProof.rotationZInverseRule_qci_context_both_orders

#print axioms Quosep.QProof.Matrix2.rotationZ_add
#print axioms Quosep.QProof.rotationZComposeRule_sound
#print axioms Quosep.QProof.rotationZComposeRule_qci_context
