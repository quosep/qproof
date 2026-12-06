//! Runtime-free Rust export of the versioned rule catalog defined by QProof.
//!
//! The Lean declarations remain the proof authority. This crate exposes stable
//! identifiers and theorem metadata to Rust consumers without linking Lean or
//! Mathlib. Its tests ensure every exported theorem reference names a Lean
//! declaration in the same repository; the Lean CI job separately kernel-checks
//! those declarations and runs the axiom audit.

/// Stable identifiers exported to downstream rewrite tooling.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum RuleId {
    PauliXInvolution,
    PauliYInvolution,
    PauliZInvolution,
    PhaseSAdjointInverse,
    PhaseTAdjointInverse,
    PhaseSSquareZ,
    HadamardInvolution,
    ControlledSwapInvolution,
    CzInvolution,
    SwapInvolution,
    RotationXInverse,
    RotationYInverse,
    RotationZInverse,
    RotationZCompose,
}

impl RuleId {
    pub const fn stable_name(self) -> &'static str {
        match self {
            Self::PauliXInvolution => "pauli.x.involution",
            Self::PauliYInvolution => "pauli.y.involution",
            Self::PauliZInvolution => "pauli.z.involution",
            Self::PhaseSAdjointInverse => "phase.s.adjoint-inverse",
            Self::PhaseTAdjointInverse => "phase.t.adjoint-inverse",
            Self::PhaseSSquareZ => "phase.s.square-z",
            Self::HadamardInvolution => "hadamard.involution",
            Self::ControlledSwapInvolution => "controlled-swap.involution",
            Self::CzInvolution => "cz.involution",
            Self::SwapInvolution => "swap.involution",
            Self::RotationXInverse => "rotation.rx.inverse",
            Self::RotationYInverse => "rotation.ry.inverse",
            Self::RotationZInverse => "rotation.rz.inverse",
            Self::RotationZCompose => "rotation.rz.compose",
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum GateSymbol {
    I,
    X,
    Y,
    Z,
    H,
    S,
    Sdg,
    T,
    Tdg,
    Rx,
    Ry,
    Rz,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct RulePattern {
    pub left: GateSymbol,
    pub right: GateSymbol,
    pub replacement: GateSymbol,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ControlledRuleDescriptor {
    pub id: RuleId,
    pub version: u32,
    pub equivalence: EquivalenceKind,
    pub theorem_ref: &'static str,
    pub circuit_context_theorem_ref: &'static str,
    pub precondition: &'static str,
}

/// Structural descriptor for a two-qubit rule whose operands are not
/// representable by the single-qubit GateSymbol pattern table.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct MultiQubitRuleDescriptor {
    pub id: RuleId,
    pub version: u32,
    pub equivalence: EquivalenceKind,
    pub theorem_ref: &'static str,
    pub circuit_context_theorem_ref: &'static str,
    pub precondition: &'static str,
}

pub const CZ_INVOLUTION_RULE_V1: MultiQubitRuleDescriptor = MultiQubitRuleDescriptor {
    id: RuleId::CzInvolution,
    version: 1,
    equivalence: EquivalenceKind::ExactOperator,
    theorem_ref: "Quosep.QProof.czInvolutionRule_sound",
    circuit_context_theorem_ref: "Quosep.QProof.czInvolutionRule_qci_context",
    precondition: "two adjacent CZ operations with the same ordered pair of distinct targets",
};

pub const SWAP_INVOLUTION_RULE_V1: MultiQubitRuleDescriptor = MultiQubitRuleDescriptor {
    id: RuleId::SwapInvolution,
    version: 1,
    equivalence: EquivalenceKind::ExactOperator,
    theorem_ref: "Quosep.QProof.swapInvolutionRule_sound",
    circuit_context_theorem_ref: "Quosep.QProof.swapInvolutionRule_qci_context",
    precondition: "two adjacent SWAP operations with the same ordered pair of distinct targets",
};

/// Parameterized rewrite rule with symbolic angle relationships.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ParameterizedRuleDescriptor {
    pub id: RuleId,
    pub version: u32,
    pub equivalence: EquivalenceKind,
    pub theorem_ref: &'static str,
    pub circuit_context_theorem_ref: &'static str,
    pub precondition: &'static str,
}

pub const ROTATION_Z_COMPOSITION_RULE_V1: ParameterizedRuleDescriptor =
    ParameterizedRuleDescriptor {
        id: RuleId::RotationZCompose,
        version: 1,
        equivalence: EquivalenceKind::ExactOperator,
        theorem_ref: "Quosep.QProof.rotationZComposeRule_sound",
        circuit_context_theorem_ref: "Quosep.QProof.rotationZComposeRule_qci_context",
        precondition: "adjacent Rz gates on the same target with identical ordered controls; replace angles a and b with a+b",
    };

pub const CONTROLLED_SWAP_RULE_V1: ControlledRuleDescriptor = ControlledRuleDescriptor {
    id: RuleId::ControlledSwapInvolution,
    version: 1,
    equivalence: EquivalenceKind::ExactOperator,
    theorem_ref: "Quosep.QProof.controlledSwapInvolutionRule_sound",
    circuit_context_theorem_ref: "Quosep.QProof.controlledSwapInvolutionRule_qci_context",
    precondition: "two adjacent controlled-SWAP operations with identical ordered targets and identical ordered positive/negative controls; targets distinct and controls disjoint from both targets",
};

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum EquivalenceKind {
    ExactOperator,
    UpToGlobalPhase,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct RuleDescriptor {
    pub id: RuleId,
    pub version: u32,
    pub equivalence: EquivalenceKind,
    pub theorem_ref: &'static str,
    pub circuit_context_theorem_ref: &'static str,
    pub controlled_circuit_context_theorem_ref: &'static str,
    pub precondition: &'static str,
    pub patterns: &'static [RulePattern],
}

/// Semantic version of the exported catalog schema and rule set.
pub const CATALOG_REVISION: &str = "qproof-catalog-v2";

const XX: &[RulePattern] = &[RulePattern {
    left: GateSymbol::X,
    right: GateSymbol::X,
    replacement: GateSymbol::I,
}];
const YY: &[RulePattern] = &[RulePattern {
    left: GateSymbol::Y,
    right: GateSymbol::Y,
    replacement: GateSymbol::I,
}];
const ZZ: &[RulePattern] = &[RulePattern {
    left: GateSymbol::Z,
    right: GateSymbol::Z,
    replacement: GateSymbol::I,
}];
const SS_DG: &[RulePattern] = &[
    RulePattern {
        left: GateSymbol::S,
        right: GateSymbol::Sdg,
        replacement: GateSymbol::I,
    },
    RulePattern {
        left: GateSymbol::Sdg,
        right: GateSymbol::S,
        replacement: GateSymbol::I,
    },
];
const TT_DG: &[RulePattern] = &[
    RulePattern {
        left: GateSymbol::T,
        right: GateSymbol::Tdg,
        replacement: GateSymbol::I,
    },
    RulePattern {
        left: GateSymbol::Tdg,
        right: GateSymbol::T,
        replacement: GateSymbol::I,
    },
];
const SS: &[RulePattern] = &[RulePattern {
    left: GateSymbol::S,
    right: GateSymbol::S,
    replacement: GateSymbol::Z,
}];
const RX_INVERSE: &[RulePattern] = &[RulePattern {
    left: GateSymbol::Rx,
    right: GateSymbol::Rx,
    replacement: GateSymbol::I,
}];
const RY_INVERSE: &[RulePattern] = &[RulePattern {
    left: GateSymbol::Ry,
    right: GateSymbol::Ry,
    replacement: GateSymbol::I,
}];
const RZ_INVERSE: &[RulePattern] = &[RulePattern {
    left: GateSymbol::Rz,
    right: GateSymbol::Rz,
    replacement: GateSymbol::I,
}];
const HH: &[RulePattern] = &[RulePattern {
    left: GateSymbol::H,
    right: GateSymbol::H,
    replacement: GateSymbol::I,
}];

/// Finds a canonical v1 rewrite pattern by ordered gate symbols.
pub fn match_pattern(
    left: GateSymbol,
    right: GateSymbol,
) -> Option<(&'static RuleDescriptor, GateSymbol)> {
    RULES_V1.iter().find_map(|rule| {
        rule.patterns
            .iter()
            .find(|pattern| pattern.left == left && pattern.right == right)
            .map(|pattern| (rule, pattern.replacement))
    })
}

/// The canonical, ordered QProof v1 rule catalog.
///
/// Update this table only alongside the matching Lean declarations and
/// successful Lean build + axiom audit. Changing a rule's preconditions or
/// equivalence strength requires a new rule version.
pub const RULES_V1: &[RuleDescriptor] = &[
    RuleDescriptor {
        id: RuleId::PauliXInvolution,
        version: 1,
        equivalence: EquivalenceKind::ExactOperator,
        theorem_ref: "Quosep.QProof.pauliXRule_sound",
        circuit_context_theorem_ref: "Quosep.QProof.pauliXRule_qci_embedded_context",
        controlled_circuit_context_theorem_ref:
            "Quosep.QProof.pauliXRule_qci_controlled_embedded_context",
        precondition: "two adjacent X gates with identical controls on the same target",
        patterns: XX,
    },
    RuleDescriptor {
        id: RuleId::PauliYInvolution,
        version: 1,
        equivalence: EquivalenceKind::ExactOperator,
        theorem_ref: "Quosep.QProof.pauliYRule_sound",
        circuit_context_theorem_ref: "Quosep.QProof.pauliYRule_qci_embedded_context",
        controlled_circuit_context_theorem_ref:
            "Quosep.QProof.pauliYRule_qci_controlled_embedded_context",
        precondition: "two adjacent Y gates with identical controls on the same target",
        patterns: YY,
    },
    RuleDescriptor {
        id: RuleId::PauliZInvolution,
        version: 1,
        equivalence: EquivalenceKind::ExactOperator,
        theorem_ref: "Quosep.QProof.pauliZRule_sound",
        circuit_context_theorem_ref: "Quosep.QProof.pauliZRule_qci_embedded_context",
        controlled_circuit_context_theorem_ref:
            "Quosep.QProof.pauliZRule_qci_controlled_embedded_context",
        precondition: "two adjacent Z gates with identical controls on the same target",
        patterns: ZZ,
    },
    RuleDescriptor {
        id: RuleId::PhaseSAdjointInverse,
        version: 1,
        equivalence: EquivalenceKind::ExactOperator,
        theorem_ref: "Quosep.QProof.phaseSAdjointInverseRule_sound",
        circuit_context_theorem_ref:
            "Quosep.QProof.phaseSAdjointInverseRule_qci_embedded_context_both_orders",
        controlled_circuit_context_theorem_ref:
            "Quosep.QProof.phaseSAdjointInverseRule_qci_controlled_embedded_context_both_orders",
        precondition:
            "adjacent S and Sdg gates in either order with identical controls on the same target",
        patterns: SS_DG,
    },
    RuleDescriptor {
        id: RuleId::PhaseTAdjointInverse,
        version: 1,
        equivalence: EquivalenceKind::ExactOperator,
        theorem_ref: "Quosep.QProof.phaseTAdjointInverseRule_sound",
        circuit_context_theorem_ref:
            "Quosep.QProof.phaseTAdjointInverseRule_qci_embedded_context_both_orders",
        controlled_circuit_context_theorem_ref:
            "Quosep.QProof.phaseTAdjointInverseRule_qci_controlled_embedded_context_both_orders",
        precondition:
            "adjacent T and Tdg gates in either order with identical controls on the same target",
        patterns: TT_DG,
    },
    RuleDescriptor {
        id: RuleId::PhaseSSquareZ,
        version: 1,
        equivalence: EquivalenceKind::ExactOperator,
        theorem_ref: "Quosep.QProof.phaseSSquareZRule_sound",
        circuit_context_theorem_ref: "Quosep.QProof.phaseSSquareZRule_qci_embedded_context",
        controlled_circuit_context_theorem_ref:
            "Quosep.QProof.phaseSSquareZRule_qci_controlled_embedded_context",
        precondition: "two adjacent S gates with identical controls on the same target",
        patterns: SS,
    },
    RuleDescriptor {
        id: RuleId::HadamardInvolution,
        version: 1,
        equivalence: EquivalenceKind::ExactOperator,
        theorem_ref: "Quosep.QProof.hadamardInvolutionRule_sound",
        circuit_context_theorem_ref: "Quosep.QProof.hadamardInvolutionRule_qci_embedded_context",
        controlled_circuit_context_theorem_ref:
            "Quosep.QProof.hadamardInvolutionRule_qci_controlled_embedded_context",
        precondition: "two adjacent H gates with identical controls on the same target",
        patterns: HH,
    },

    RuleDescriptor {
        id: RuleId::RotationXInverse,
        version: 1,
        equivalence: EquivalenceKind::ExactOperator,
        theorem_ref: "Quosep.QProof.rotationXInverseRule_sound_both_orders",
        circuit_context_theorem_ref: "Quosep.QProof.rotationXInverseRule_qci_context_both_orders",
        controlled_circuit_context_theorem_ref: "Quosep.QProof.rotationXInverseRule_qci_context_both_orders",
        precondition: "adjacent Rx gates on the same target with identical ordered controls and exactly one finite AngleF64Rad parameter each; the angles must be exact negatives",
        patterns: RX_INVERSE,
    },
    RuleDescriptor {
        id: RuleId::RotationYInverse,
        version: 1,
        equivalence: EquivalenceKind::ExactOperator,
        theorem_ref: "Quosep.QProof.rotationYInverseRule_sound_both_orders",
        circuit_context_theorem_ref: "Quosep.QProof.rotationYInverseRule_qci_context_both_orders",
        controlled_circuit_context_theorem_ref: "Quosep.QProof.rotationYInverseRule_qci_context_both_orders",
        precondition: "adjacent Ry gates on the same target with identical ordered controls and exactly one finite AngleF64Rad parameter each; the angles must be exact negatives",
        patterns: RY_INVERSE,
    },
    RuleDescriptor {
        id: RuleId::RotationZInverse,
        version: 1,
        equivalence: EquivalenceKind::ExactOperator,
        theorem_ref: "Quosep.QProof.rotationZInverseRule_sound_both_orders",
        circuit_context_theorem_ref: "Quosep.QProof.rotationZInverseRule_qci_context_both_orders",
        controlled_circuit_context_theorem_ref: "Quosep.QProof.rotationZInverseRule_qci_context_both_orders",
        precondition: "adjacent Rz gates on the same target with identical ordered controls and exactly one finite AngleF64Rad parameter each; the angles must be exact negatives",
        patterns: RZ_INVERSE,
    },
];

#[cfg(test)]
mod tests {
    use super::*;

    const LEAN_RULES: &str = include_str!("../QProof/Rules.lean");
    const LEAN_SEMANTICS: &str = include_str!("../QProof/Semantics.lean");
    const LEAN_MULTI_QUBIT: &str = include_str!("../QProof/MultiQubit.lean");

    fn qci_gate_symbol(gate: quosep_qci::Gate) -> Option<GateSymbol> {
        use quosep_qci::Gate as QciGate;
        Some(match gate {
            QciGate::I => GateSymbol::I,
            QciGate::X => GateSymbol::X,
            QciGate::Y => GateSymbol::Y,
            QciGate::Z => GateSymbol::Z,
            QciGate::H => GateSymbol::H,
            QciGate::S => GateSymbol::S,
            QciGate::Sdg => GateSymbol::Sdg,
            QciGate::T => GateSymbol::T,
            QciGate::Tdg => GateSymbol::Tdg,
            QciGate::Rx => GateSymbol::Rx,
            QciGate::Ry => GateSymbol::Ry,
            QciGate::Rz => GateSymbol::Rz,
            QciGate::Cz | QciGate::Swap => return None,
        })
    }

    #[test]
    fn rotation_inverse_rules_have_stable_patterns_and_theorems() {
        for (left, right, id, theorem) in [
            (
                GateSymbol::Rx,
                GateSymbol::Rx,
                RuleId::RotationXInverse,
                "rotationXInverseRule_sound_both_orders",
            ),
            (
                GateSymbol::Ry,
                GateSymbol::Ry,
                RuleId::RotationYInverse,
                "rotationYInverseRule_sound_both_orders",
            ),
            (
                GateSymbol::Rz,
                GateSymbol::Rz,
                RuleId::RotationZInverse,
                "rotationZInverseRule_sound_both_orders",
            ),
        ] {
            let (rule, replacement) = match_pattern(left, right).unwrap();
            assert_eq!(rule.id, id);
            assert_eq!(replacement, GateSymbol::I);
            assert!(LEAN_RULES.contains(&format!("theorem {theorem}")));
            assert_eq!(rule.equivalence, EquivalenceKind::ExactOperator);
            assert!(rule.precondition.contains("AngleF64Rad"));
            assert!(rule.precondition.contains("exact negatives"));
        }
    }

    #[test]
    fn parameterized_rotation_composition_has_stable_theorem_metadata() {
        let rule = ROTATION_Z_COMPOSITION_RULE_V1;
        assert_eq!(rule.id.stable_name(), "rotation.rz.compose");
        assert_eq!(rule.version, 1);
        assert_eq!(rule.equivalence, EquivalenceKind::ExactOperator);
        assert!(rule.precondition.contains("a+b"));
        for theorem in [rule.theorem_ref, rule.circuit_context_theorem_ref] {
            let declaration = theorem.rsplit('.').next().unwrap();
            assert!(
                LEAN_RULES.contains(&format!("theorem {declaration}")),
                "Lean declaration missing: {theorem}"
            );
        }
        assert!(LEAN_SEMANTICS.contains("theorem rotationZ_add"));
        assert!(LEAN_RULES.contains("=> \"rotation.rz.compose\""));
        assert_eq!(CATALOG_REVISION, "qproof-catalog-v2");
    }

    #[test]
    fn controlled_swap_rule_has_stable_theorem_metadata() {
        assert_eq!(
            CONTROLLED_SWAP_RULE_V1.id.stable_name(),
            "controlled-swap.involution"
        );
        assert_eq!(CONTROLLED_SWAP_RULE_V1.version, 1);
        assert_eq!(
            CONTROLLED_SWAP_RULE_V1.equivalence,
            EquivalenceKind::ExactOperator
        );
        for theorem in [
            CONTROLLED_SWAP_RULE_V1.theorem_ref,
            CONTROLLED_SWAP_RULE_V1.circuit_context_theorem_ref,
        ] {
            let declaration = theorem.rsplit('.').next().unwrap();
            assert!(
                LEAN_RULES.contains(&format!("theorem {declaration}")),
                "Lean declaration missing: {theorem}"
            );
        }
        assert!(LEAN_RULES.contains("controlled-swap.involution"));
    }

    #[test]
    fn multi_qubit_involution_rules_have_stable_theorem_metadata() {
        for rule in [CZ_INVOLUTION_RULE_V1, SWAP_INVOLUTION_RULE_V1] {
            assert_eq!(rule.version, 1);
            assert_eq!(rule.equivalence, EquivalenceKind::ExactOperator);
            assert!(rule.precondition.contains("distinct targets"));
            for theorem in [rule.theorem_ref, rule.circuit_context_theorem_ref] {
                let declaration = theorem.rsplit('.').next().unwrap();
                assert!(
                    LEAN_RULES.contains(&format!("theorem {declaration}")),
                    "Lean declaration missing: {theorem}"
                );
            }
        }
        assert_eq!(CZ_INVOLUTION_RULE_V1.id.stable_name(), "cz.involution");
        assert_eq!(SWAP_INVOLUTION_RULE_V1.id.stable_name(), "swap.involution");
        assert!(LEAN_RULES.contains("=> \"cz.involution\""));
        assert!(LEAN_RULES.contains("=> \"swap.involution\""));
    }

    #[test]
    fn catalog_has_unique_stable_ids_and_rule_versions() {
        for (index, rule) in RULES_V1.iter().enumerate() {
            assert_eq!(rule.version, 1);
            assert!(!rule.id.stable_name().is_empty());
            assert!(RULES_V1[index + 1..]
                .iter()
                .all(|other| other.id != rule.id));
        }
    }

    #[test]
    fn stable_rule_ids_and_versions_match_the_lean_catalog() {
        assert!(LEAN_RULES.contains("def RuleId.version (_ : RuleId) : Nat := 1"));
        for rule in RULES_V1 {
            assert!(
                LEAN_RULES.contains(&format!("=> \"{}\"", rule.id.stable_name())),
                "Lean stable RuleId mapping missing: {}",
                rule.id.stable_name()
            );
            assert_eq!(rule.version, 1);
        }
    }

    #[test]
    fn every_exported_theorem_reference_exists_in_lean_source() {
        for rule in RULES_V1 {
            for theorem in [
                rule.theorem_ref,
                rule.circuit_context_theorem_ref,
                rule.controlled_circuit_context_theorem_ref,
            ] {
                let declaration = theorem.rsplit('.').next().unwrap();
                assert!(
                    LEAN_RULES.contains(&format!("theorem {declaration}")),
                    "Lean declaration missing for {}: {theorem}",
                    rule.id.stable_name()
                );
            }
        }
    }

    #[test]
    fn qci_v1_gate_mapping_matches_the_lean_formal_subset() {
        use quosep_qci::Gate as QciGate;

        let supported = [
            (QciGate::I, GateSymbol::I, "I", "Matrix2.identity"),
            (QciGate::X, GateSymbol::X, "X", "Matrix2.pauliX"),
            (QciGate::Y, GateSymbol::Y, "Y", "Matrix2.pauliY"),
            (QciGate::Z, GateSymbol::Z, "Z", "Matrix2.pauliZ"),
            (QciGate::H, GateSymbol::H, "H", "Matrix2.hadamard"),
            (QciGate::S, GateSymbol::S, "S", "Matrix2.phaseS"),
            (QciGate::Sdg, GateSymbol::Sdg, "Sdg", "Matrix2.phaseSdg"),
            (QciGate::T, GateSymbol::T, "T", "Matrix2.phaseT"),
            (QciGate::Tdg, GateSymbol::Tdg, "Tdg", "Matrix2.phaseTdg"),
        ];

        for (qci_gate, symbol, lean_constructor, operator) in supported {
            assert_eq!(qci_gate_symbol(qci_gate), Some(symbol));
            assert!(
                LEAN_SEMANTICS.contains(&format!("  | {lean_constructor}\n")),
                "Lean gate constructor missing: {lean_constructor}"
            );
            assert!(
                LEAN_SEMANTICS.contains(&format!(".{lean_constructor} => {operator}")),
                "Lean operator mapping missing for {lean_constructor}"
            );
        }

        let rotations = [
            (QciGate::Rx, GateSymbol::Rx, "Rx", "Matrix2.rotationX"),
            (QciGate::Ry, GateSymbol::Ry, "Ry", "Matrix2.rotationY"),
            (QciGate::Rz, GateSymbol::Rz, "Rz", "Matrix2.rotationZ"),
        ];
        for (qci_gate, symbol, constructor, operator) in rotations {
            assert_eq!(qci_gate_symbol(qci_gate), Some(symbol));
            assert!(
                LEAN_SEMANTICS.contains(&format!("  | {constructor}\n")),
                "Lean rotation axis missing: {constructor}"
            );
            assert!(
                LEAN_SEMANTICS.contains(&format!(".{constructor}, angle => {operator} angle")),
                "Lean rotation operator missing: {constructor}"
            );
        }

        for unsupported in [QciGate::Cz, QciGate::Swap] {
            assert_eq!(qci_gate_symbol(unsupported), None);
        }
    }

    #[test]
    fn qci_operation_order_and_control_fields_match_the_lean_model() {
        use quosep_qci::{Circuit, Control, GateOperation, Operation};

        let mut circuit = Circuit::new(3);
        let mut controlled_x = GateOperation::new(quosep_qci::Gate::X, vec![0]);
        controlled_x.controls = vec![
            Control {
                qubit: 1,
                value: true,
            },
            Control {
                qubit: 2,
                value: false,
            },
        ];
        circuit.operations.push(Operation::Gate(controlled_x));
        circuit.operations.push(Operation::Gate(GateOperation::new(
            quosep_qci::Gate::H,
            vec![2],
        )));
        circuit.validate().unwrap();

        let mapped: Vec<_> = circuit
            .operations
            .iter()
            .map(|operation| {
                let Operation::Gate(gate) = operation else {
                    panic!("fixture contains only gates");
                };
                (
                    qci_gate_symbol(gate.gate).unwrap(),
                    gate.targets[0],
                    gate.controls
                        .iter()
                        .map(|control| (control.qubit, control.value))
                        .collect::<Vec<_>>(),
                )
            })
            .collect();

        assert_eq!(
            mapped,
            vec![
                (GateSymbol::X, 0, vec![(1, true), (2, false)]),
                (GateSymbol::H, 2, vec![]),
            ]
        );
        assert!(LEAN_SEMANTICS.contains("abbrev QciControl (n : Nat) := Fin n × Bool"));
        assert!(LEAN_SEMANTICS.contains("basis control.1 = control.2"));
        assert!(LEAN_SEMANTICS.contains("operations.foldl"));
        assert!(LEAN_SEMANTICS.contains("controls : List (QciControl n)"));
    }

    #[test]
    fn v1_rules_are_exact_operator_equalities() {
        assert_eq!(RULES_V1.len(), 10);
        assert_eq!(
            match_pattern(GateSymbol::Sdg, GateSymbol::S).unwrap().1,
            GateSymbol::I
        );
        assert_eq!(
            match_pattern(GateSymbol::S, GateSymbol::S).unwrap().1,
            GateSymbol::Z
        );
        assert_eq!(
            match_pattern(GateSymbol::T, GateSymbol::Tdg).unwrap().1,
            GateSymbol::I
        );
        assert_eq!(
            match_pattern(GateSymbol::Tdg, GateSymbol::T).unwrap().1,
            GateSymbol::I
        );
        assert!(match_pattern(GateSymbol::X, GateSymbol::Y).is_none());
        assert!(RULES_V1
            .iter()
            .all(|rule| rule.equivalence == EquivalenceKind::ExactOperator));
    }
}
