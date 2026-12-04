# proofmatch-circuits

Circom circuit and Groth16 (BLS12-381) proving artifacts for ProofMatch: prove a private balance ≥ a public threshold.

Part of the ProofMatch trio: [proofmatch-circuits](https://github.com/silky50882748y/proofmatch-circuits) → [proofmatch-contracts](https://github.com/silky50882748y/proofmatch-contracts) → [proofmatch-app](https://github.com/silky50882748y/proofmatch-app).

## Circuit

`circuits/proof_of_funds.circom`: `balance` (private) ≥ `threshold` (public), both range-checked to 64 bits with `Num2Bits`. It has 200 constraints. Public signals are `["1", threshold]`.

## Use

```
npm install
npm run export            # -> circuits/build/vk_arg.json, the proofmatch-contracts constructor arg
npm run export fixtures   # -> circuits/build/fixtures.rs, a real proof for proofmatch-contracts tests
```

The committed `circuits/build/` holds the artifacts behind the live testnet deployment: the `.r1cs`, the witness `.wasm`, `proof_of_funds_final.zkey` and `verification_key.json`. **proofmatch-app vendors these files.** Running `npm run setup` (which needs circom ≥ 2.2) makes a new proving key. After that you must redeploy the contract, regenerate the contract fixtures and re-vendor the app's `circuits/`.

## Trusted setup: demo-grade

The setup was run by a single party on a single machine. Whoever holds that machine's toxic waste could forge proofs. Before any real use, run a multi-party ceremony (at least 3 independent contributors plus a public beacon).
