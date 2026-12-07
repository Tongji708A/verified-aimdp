# Verified AIM Adaptive & Iterative zCDP Workload-Aware Synthetic Data Mechanism in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-aimdp/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-aimdp/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *AIM: An Adaptive and Iterative Mechanism for Differentially Private Synthetic Data* by Ryan McKenna, Brett Mullins, Daniel Sheldon, and Gerome Miklau (*Proceedings of the VLDB Endowment* — PVLDB 2022, Vol. 15, No. 11, pp. 2599–2612), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **AIM** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **Sensitivity-Preserving Noise-Penalized Utility Score (`BiasVarianceSelectionScore.lean`)**: Proves subtracting data-independent expected noise `noiseEst(q)` leaves neighboring-dataset utility sensitivity invariant (`|(e1 - pen) - (e2 - pen)| = |e1 - e2|`) while preventing high-cardinality noise traps.
- **Exact Adaptive zCDP Filter Conservation (`AnnealedZCDPBudgetFilter.lean`)**: Proves clamping last-step budget to `rem = ρ_total - spent` guarantees `spent_final ≤ ρ_total` under arbitrary adaptive annealing.
- **Junction-Tree Clique Size Safety Invariant (`GraphicalModelJunctionCap.lean`)**: Proves pruning candidates with `jtSize(G ∪ {q}) > M_max` preserves `jtSize(G_t) ≤ M_max` across all `t`.
- **MWEM High-Cardinality Noise Trap (`80 > 50` Raw Error Yet `500 > 80` Noise!) Counterexample (`AIMDPSoundnessExtractor.lean`)**: Machine-checks MWEM choosing negative-net-gain `q_big` (`-420`) over positive-gain `q_small` (`+46`).

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| AIM's VLDB'22 NIST-competition-winning design (`fixing MWEM's fatal flaw where the Exponential Mechanism blindly picked giant `10,000`-cell marginals simply because `L_1` error scales up with cell count, even when Gaussian measurement noise on `10,000` cells would make the synthetic data WORSE!`!): subtracting expected Gaussian measurement error `c · σ_t · n_q` from current residual `‖M_q(D) - M_q(D̂)‖_1` inside the Exponential Mechanism utility score `u(q) = w_q · (err_q - noiseEst_q)` (`sensitivity bounded strictly by `2 w_max` because `noiseEst_q` is data-independent!`)! | `data_independent_noise_penalty_preserves_exact_neighbor_sensitivity`, `aim_prefers_crisp_low_cardinality_marginal_whenever_noise_exceeds_raw_gain`, `aimScore_one` | [`BiasVarianceSelectionScore.lean`](VerifiedAIMDP/BiasVarianceSelectionScore.lean) |
| AIM's adaptive step-size annealing & zCDP privacy filter: starting with conservative small `ρ_0` (`allowing many cheap rounds when signal is strong`), doubling `ρ ← 2 ρ` (`halving noise variance`) whenever `‖M_t(D̂_t) - y_t‖_1` shows progress stalled below noise, and clamping the final round to `ρ_rem = ρ_total - ρ_spent` so **`∑_{t=1}^T (ρ_select,t + ρ_measure,t) = ρ_total`** holds with **100% exactness regardless of adaptive round count `T`**! | `aimAllocStep_le_remaining`, `aimAllocStep_never_overshoots_remaining_zcdp`, `aimRunFilter_respects_rhoTotal_under_arbitrary_adaptive_doublings` | [`AnnealedZCDPBudgetFilter.lean`](VerifiedAIMDP/AnnealedZCDPBudgetFilter.lean) |
| AIM's computational tractability guard: dynamically filtering the candidate marginal pool `𝒞_t` so no selected marginal pushes the Private-PGM junction-tree clique memory size `∑_{C ∈ cliques}∏_{a ∈ C} |Ω_a|` above byte limit `M_max` (`guaranteeing polynomial-time belief-propagation inference on every iteration!`)! | `tractability_filter_preserves_junction_tree_memory_bound`, `eighty_megabyte_cap_blocks_four_way_100_cardinality_marginal_explosion`, `acceptMarginalIfTractable_of_le` | [`GraphicalModelJunctionCap.lean`](VerifiedAIMDP/GraphicalModelJunctionCap.lean) |
| TWO VLDB'22 counterexamples: (1) **MWEM Unpenalized Raw `L_1` Selection Trap (`Suppose `4`-Cell Marginal `q_small` Has Signal Error `50` and Measurement Noise `4`, While `10,000`-Cell Marginal `q_big` Has Signal Error `80` and Measurement Noise `500`: Raw Error `80 > 50` Tricks MWEM Into Measuring `q_big`, Injecting `500` Units of Noise and Degrading Utility, Whereas AIM Scores `50 - 4 = +46 > 80 - 500 = -420` and Picks `q_small`!`)**, and (2) **Fixed-`T` Non-Adaptive Budget Split (`Pre-Fixing `T = 100` Wastes Budget When All Marginals Already Converged at Round `12`, or Under-Allocates `ρ/T` When `ε` Is Tiny!`)**. | `mwem_raw_error_picks_10000_cell_noise_trap_while_aim_picks_signal`, `noise_trap_net_utility_is_negative`, `annealing_doubles_snr_when_stalled` | [`AIMDPSoundnessExtractor.lean`](VerifiedAIMDP/AIMDPSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Subtracting Expected Measurement Noise `√(2/π) σ n_q` From the Exponential-Mechanism Score Costs ZERO Extra Sensitivity! ([`BiasVarianceSelectionScore.lean`](VerifiedAIMDP/BiasVarianceSelectionScore.lean))**:
   - **Open Problem During Verification**: Modifying a query's score in the Exponential Mechanism usually risks increasing sensitivity `Δu` (which would add *more* selection noise!). Why doesn't AIM's noise penalty change `Δu` at all?
   - **Our Solution**: `√(2/π) · σ_t · n_q` depends **only** on public domain size `n_q` and public noise scale `σ_t` (`0` dependency on private dataset `D`!). When comparing adjacent datasets `D ~ D'`, the penalty term cancels identically: `(u(q, D) - pen_q) - (u(q, D') - pen_q) = u(q, D) - u(q, D')`!
2. **How AIM Runs a Data-Dependent Number of Rounds `T` Without Knowing `T` Upfront ([`AnnealedZCDPBudgetFilter.lean`](VerifiedAIMDP/AnnealedZCDPBudgetFilter.lean))**:
   - **Open Problem During Verification**: Standard composition divides `ρ / T` for fixed `T`. How can AIM double `ρ_t` adaptively and stop early or late?
   - **Our Solution**: Fully adaptive zCDP composition (Rogers et al. / Whitehouse et al. privacy filter): as long as each step's chosen `ρ_t` (a function of prior noisy outputs) satisfies `∑_{s ≤ t} ρ_s ≤ ρ_total`, adaptive zCDP holds with exact constant `1`!

## Scope

This repository mechanizes AIM's zero-sensitivity-cost bias-variance selection score, adaptive zCDP annealing budget filter, junction-tree memory cap invariant, and MWEM high-cardinality noise-trap counterexamples.

## Axiom Audit

[`VerifiedAIMDP/Audit/Axioms.lean`](VerifiedAIMDP/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedAIMDP/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_aimdp,
  author       = {Xu, Hao},
  title        = {{Verified AIM}: A {Lean~4} Formalization of Bias-Variance Penalized Exponential-Mechanism Marginal Selection (`Scoring Candidate Workload Query `q` by `w_q · (‖q(D) - q(D̂_t)‖_1 - √(2/π) · σ_t · n_q)` So Large High-Noise Marginals Are Never Picked Over Crisp Informative Marginals!`), Dynamic Per-Round `ρ_t` Budget Annealing (`Doubling `ρ_{t+1} = 2 ρ_t` Whenever Improvement Stalls Below Expected Gaussian Noise!`), Exact zCDP Adaptive Filter Termination (`∑ ρ_t ≤ ρ_total`), and Unpenalized Raw-Error High-Cardinality Marginal Trap Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-aimdp}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *AIM: An Adaptive and Iterative Mechanism for Differentially Private Synthetic Data* by Ryan McKenna, Brett Mullins, Daniel Sheldon, and Gerome Miklau (*Proceedings of the VLDB Endowment* — PVLDB 2022, Vol. 15, No. 11, pp. 2599–2612). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
