# Quosep QProof

QProof is Quosep's algorithm-independent formal verification foundation. It contains mathematical gate semantics, reusable operator lemmas, circuit-context theorems, and a versioned Rust proof catalog consumed by QOpt and QShrink.

## Verified scope

The current Lean build, axiom audit, and Rust catalog checks passed in [QProof CI](https://github.com/quosep/qproof/actions/runs/47779319946). The accepted axiom set remains `propext`, `Classical.choice`, and `Quot.sound`.

The formal library includes:

- Pauli X/Y/Z involutions.
- S/Sdg and T/Tdg inverse pairs in both operation orders.
- $S^2=Z$ and $H^2=I$.
- Parameterized Rx/Ry/Rz inverse pairs for arbitrary real angles, in both operation orders.
- Arbitrary-width embeddings over computational-basis states.
- Controlled one-qubit gates with positive/negative controls.
- CZ, SWAP, and controlled-SWAP semantics over arbitrary-width registers, including context-preserving cancellation theorems for repeated CZ/SWAP pairs.

Stable rule IDs, theorem references, structural preconditions, and equivalence kinds are exported by the runtime-free Rust crate `quosep-qproof-catalog`. It has no Lean/Mathlib runtime dependency. CI checks the exported theorem names against the Lean source, while the Lean job kernel-checks the proof declarations and axiom audit.

## Multi-qubit rewrite rules

The catalog exports `cz.involution` and `swap.involution`; their compatibility is governed by QProof's SemVer. Both rules require adjacent operations with the same ordered, distinct target pair. Their Lean context theorems lift cancellation through arbitrary preceding and following state transformations. Controlled-SWAP remains a separate rule with the additional control/target disjointness precondition.

## Parameterized rotation semantics

QProof defines the standard single-qubit rotations for a real angle $\theta$:

- $R_x(\theta)=\begin{bmatrix}\cos(\theta/2)&-i\sin(\theta/2)\\-i\sin(\theta/2)&\cos(\theta/2)\end{bmatrix}$
- $R_y(\theta)=\begin{bmatrix}\cos(\theta/2)&-\sin(\theta/2)\\\sin(\theta/2)&\cos(\theta/2)\end{bmatrix}$
- $R_z(\theta)=\operatorname{diag}(e^{-i\theta/2},e^{i\theta/2})$

For each axis, QProof proves both orders of the exact inverse identity:

$R_{\mathrm{axis}}(-\theta)R_{\mathrm{axis}}(\theta)=I$ and $R_{\mathrm{axis}}(\theta)R_{\mathrm{axis}}(-\theta)=I$.

The corresponding arbitrary-width and controlled-context theorems lift these local identities through arbitrary preceding and following quantum-state transformations. The theorem is over real angles; it does not assume a particular surrounding gate language.

The Rust consumer bridge to QCI is deliberately strict. A candidate must have the same rotation axis, target, and identical ordered controls; both parameters must be finite `AngleF64Rad` values, and the second binary64 value must equal the exact IEEE-754 negation of the first. No approximate-angle tolerance is used. The finite binary64 value is interpreted as its exact binary-rational real value for this precondition; the Lean theorem itself does not model floating-point trigonometric evaluation. QSim's numerical statevector checks remain an independent implementation-level validation.

The catalog exports `rotation.rx.inverse`, `rotation.ry.inverse`, and `rotation.rz.inverse` v1, plus the parameterized `rotation.rz.compose` v1 rule. The latter proves exact real-angle addition for adjacent Rz operations on the same target with identical ordered controls: $R_z(\beta)R_z(\alpha)=R_z(\alpha+\beta)$. The theorem is lifted through arbitrary preceding/following state transformations. The composition rule is intentionally separate from the fixed two-gate pattern table because its replacement parameter is computed from both source parameters. QOpt has not yet integrated this composition rule; until then, its runtime candidate generation continues to use the established exact-opposite inverse rules only.

## Arbitrary-width and context semantics

Computational-basis states are functions over `Fin n → Bool`. A $2\times2$ operator is embedded at any selected qubit. QProof proves exact matrix congruence, embedded identity action, embedded-operator composition, and rule-specific lifting through arbitrary prefix/suffix state transformations.

The local rewrite rules remain narrowly specified: gate axis/type, target, control ordering/polarity, parameters, and operation order are checked by the consumer. The mathematical context theorem itself is generic. QOpt and QShrink conservatively bridge it to QCI only for validated unitary-only circuits: gate operations, no measurement/reset/barrier, no classical bits, and no feature declarations. QCI validation supplies index bounds and parameter validity.

## Two-qubit and controlled-SWAP semantics

`QProof/MultiQubit.lean` defines QCI 1.0 CZ and SWAP over arbitrary-width computational-basis states. CZ applies a negative phase only to the $|11\rangle$ target state; SWAP exchanges two distinct target coordinates. Lean proves both gates self-inverse.

The controlled-SWAP involution theorem covers identical controlled-SWAP operations with distinct targets and any positive/negative controls disjoint from both targets. Its QCI context theorem lifts the identity through arbitrary preceding and following state transformations. QOpt and QShrink require identical ordered target pairs and identical ordered controls, and use the same unitary-only QCI context restriction.

## Phase-gate semantics

T and Tdg use diagonal phases $e^{\pm i\pi/4}$. QProof proves both inverse orders, arbitrary-width embedded-context theorems, and controlled-context theorems for identical positive/negative controls. The S/Sdg rule also covers both operation orders.

## Limitations

- The current catalog does not prove arbitrary circuit equivalence, gate commutation, or gate reordering. CZ/SWAP cancellation is limited to adjacent identical operations with identical ordered targets.
- It does not yet formalize measurement, reset, noise, dynamic classical control, or general tensor-product operators.
- The Rz composition theorem is available in QProof, but downstream QOpt candidate generation does not yet consume it. Rx/Ry angle composition, rotation commutation, and general symbolic angle algebra are not yet formalized.
- The Rust QCI matcher is a strict structural bridge, not a complete formal proof of the Rust simulator's floating-point implementation.
- Operation IDs are metadata rather than quantum semantics; consumers must preserve provenance or reject rewrites that would discard IDs.

## Toolchain and dependencies

- Lean 4.36.0 (`lean-toolchain`)
- Mathlib4 pinned to commit `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`
- The QProof library has no runtime dependency on QCI or QSim.

## Build

```sh
lake exe cache get
lake build
cargo fmt --all -- --check
cargo test --all-targets
```

The Lean kernel checks the proof terms produced by tactics. Do not use `sorry`, `admit`, new axioms, or unchecked native evaluation as proof substitutes.
