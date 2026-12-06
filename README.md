# Quosep QProof

QProof is the platform-wide formal verification foundation for Quosep. It provides machine-checked mathematical semantics, reusable lemmas, invariant statements, and versioned theorem evidence. QOpt is one consumer; QShrink, QCI, QSim/QCUDA, QPlanner, and QOrchestrator can also use its formal contracts when their mappings and preconditions are established.

## Current scope

The initial single-qubit operator identities and arbitrary-width circuit-context proofs passed Lean compilation and the explicit axiom-audit policy in [run 47476612215](https://github.com/quosep/qproof/actions/runs/47476612215). The controlled-gate context extension then passed the same checks in [run 47478814844](https://github.com/quosep/qproof/actions/runs/47478814844): Lake compiled 6,378 jobs, and the new controlled-context theorem declarations were included in `QProof/AxiomAudit.lean`. The accepted axiom set remains `propext`, `Classical.choice`, and `Quot.sound`.

The initial Lean foundation formalizes exact single-qubit operators as 2×2 complex matrices and proves:

- Pauli X, Y, and Z are involutions.
- S and Sdg are mutual inverses.
- S squared is Z.
- Hadamard squared is identity using the QCI 1.0 normalization coefficient.
- Exact matrix equality is distinct from equality up to a unit-modulus global phase; negative identity is a concrete counterexample to the converse.

Stable rewrite identifiers, version 1 descriptors, theorem references, and the Lean-side catalog are defined in `QProof/Rules.lean`. The repository also exports a runtime-free Rust crate, `quosep-qproof-catalog`, which provides the canonical stable IDs, ordered gate patterns, replacements, theorem references, preconditions, and equivalence kinds to QOpt and QShrink. The crate has no Lean/Mathlib runtime dependency; CI checks that each exported theorem name exists in the Lean source, while the separate Lean job kernel-checks the proof declarations and axiom audit. QCI v1 gate mapping, operation-array order, and positive/negative control representation fixtures pass alongside the Lean build in [run 47480991905](https://github.com/quosep/qproof/actions/runs/47480991905). The Rust catalog test suite uses QCI only as a dev dependency. This is an initial conformance layer, not yet an exhaustive proof of the Rust-to-Lean semantic correspondence.


## Two-qubit reference semantics

`QProof/MultiQubit.lean` now defines QCI 1.0 CZ and SWAP over arbitrary-width computational-basis states. CZ applies the negative phase only to the `|11⟩` target state; SWAP exchanges the two target coordinates. Lean declarations prove both gates are self-inverse (with distinct SWAP targets), and the Rust catalog tests check the QCI gate/target mapping. The Lean build and axiom audit are pending in [CI run #83](https://github.com/quosep/qproof/actions/runs/47598281705). This does not yet cover controlled two-qubit gates or general tensor-product operators.


## Controlled-SWAP semantics

`QProof/MultiQubit.lean` defines controlled SWAP over arbitrary-width computational-basis states. The exact involution theorem covers two identical controlled-SWAP operations with distinct targets and any positive/negative control predicates disjoint from both targets.

The catalog theorem `controlledSwapInvolutionRule_qci_context` lifts the local identity under arbitrary preceding and following quantum-state transformations. Its context is not restricted to a SWAP-only sequence: it is valid for any state-transforming operations before and after the pair. The lower-level `qciControlledSWAP_pair_cancellation_context` also provides a concrete controlled-SWAP-only sequence theorem.

The versioned Rust catalog exports `controlled-swap.involution` v1 with theorem references and structural preconditions. QProof exports the rule metadata without a runtime dependency on QCI. QOpt and QShrink implement QCI structural matching and require the same ordered target pair and identical ordered positive/negative controls, distinct targets, and controls disjoint from both targets. Both consumers may apply the rule in a valid unitary-only QCI circuit context; measurement, reset, barriers, classical bits, and feature-declared circuits remain outside the state-vector context contract. The caller validates the enclosing QCI circuit for index bounds. Operation IDs are metadata rather than part of the quantum semantics; consumers must preserve their provenance or reject the rewrite. QOpt and QShrink reject or skip candidates that would discard source operation IDs.

The controlled-SWAP Lean build and axiom audit passed in [CI run #110](https://github.com/quosep/qproof/actions/runs/47614117562); the catalog source revision including its explicit `ExactOperator` metadata passed Rust formatting and tests in [CI run #111](https://github.com/quosep/qproof/actions/runs/47614158381).


## T and Tdg phase semantics

The QCI single-qubit formal subset now includes T and Tdg with diagonal phases `exp(±iπ/4)`. QProof adds exact inverse identities in both operation orders, arbitrary-width embedded-context theorems, controlled-context theorems for identical positive/negative controls, and the versioned Rust catalog rule `phase.t.adjoint-inverse`. The T/Tdg declarations and axiom audit passed in [CI run #110](https://github.com/quosep/qproof/actions/runs/47614117562).


## Arbitrary-width semantics

Computational-basis states are functions over `Fin n → Bool`. A 2×2 operator is applied at any selected qubit by summing over that bit's two possible input values. Verified lemmas cover exact-matrix congruence, the embedded identity action, embedded-operator composition, sequence concatenation, and lifting each v1 adjacent-pair rewrite through arbitrary preceding/following operations.

The six v1 rewrites are proven in arbitrary-width contexts for both:
- circuits composed of uncontrolled, parameter-free I/X/Y/Z/H/S/Sdg single-qubit gates;
- circuits composed of the same single-qubit gate subset where each operation may have positive or negative controls, provided every control is disjoint from that operation's target.

For controlled rewrites, the two adjacent gates must use the same target and identical ordered control predicates. The proof includes both S/Sdg orders. The controlled context theorem permits arbitrary supported controlled or uncontrolled operations before and after the rewritten pair. QCI validation supplies the target/control disjointness precondition.

The controlled semantics and six rule-specific controlled-context theorems passed Lean build and axiom audit in [run 47478814844](https://github.com/quosep/qproof/actions/runs/47478814844). The build compiled 6,378 Lake jobs. The audit explicitly prints the six new controlled-context theorem dependencies, all within the accepted axiom set.

This is not a proof of arbitrary circuit equivalence. Arbitrary-angle rotations, controlled two-qubit gates, general tensor-product operators, measurement, reset, noise, and dynamic classical control remain outside this formalized subset.

## Toolchain and dependencies

- Lean 4.36.0 (lean-toolchain)
- Mathlib4 pinned to commit fc4f59e577feb1a4956671bc04ac18aaaf8cd842
- The QProof library has no runtime dependency on QCI or QSim.

## Build

```sh
lake exe cache get
lake build
cargo fmt --all -- --check
cargo test --all-targets
```

The Lean kernel checks the proof terms produced by tactics. Do not use sorry, admit, new axioms, or unchecked native evaluation as proof substitutes.
