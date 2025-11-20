# Meal Prep Matching and Leftover Decay

## Overview

This pull request introduces two Clarity contracts that model common meal-prep
behaviors in a simplified, compiler-friendly way:

- `lid-to-container-bipartite-matcher` – captures the idea of pairing lids and
  containers while exposing helper functions around identifiers and scores.
- `leftover-half-life-simulator` – provides a small state helper to interpret
  how “old” a leftover is and map that to a qualitative state label.

The implementation favors clarity and portability over heavy on-chain state.
It avoids traits, cross-contract calls, and complex control flow so that
`clarinet check` can be run reliably in a variety of environments.

## Changes in this branch

- Added two `.clar` contract files under `contracts/` for the matcher and
  simulator logic.
- Kept the logic intentionally lightweight, using straightforward public
  functions and derived read-only helpers.
- Ensured `Clarinet.toml` is updated so both contracts are part of the project.
- Verified that `clarinet check` succeeds for all contracts.

## How to work with these contracts

1. Use the matcher contract to reason about identifiers for lids and
   containers and to obtain simple derived scores.
2. Use the simulator contract to map an abstract “age” value (for example, a
   client-side block difference or day count) into a freshness state and
   human-readable label.

More advanced matching or storage strategies can be added in follow-up
iterations, building on top of this minimal but consistent foundation.
