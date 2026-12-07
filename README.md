# proofmatch-circuits

Circom circuit and Groth16 (BLS12-381) proving artifacts for ProofMatch: prove a private balance ≥ a public threshold.

## Who it's for

Developers building a Stellar proof-of-funds flow who need the circuit, the proving key and the exact Soroban encoding of the verifying key, or who want to audit or replace the trusted setup.

Status: demo on Stellar testnet. Not audited; see the trust assumptions below.

Part of the ProofMatch trio: [proofmatch-circuits](https://github.com/silky50882748y/proofmatch-circuits) → [proofmatch-contracts](https://github.com/silky50882748y/proofmatch-contracts) → [proofmatch-app](https://github.com/silky50882748y/proofmatch-app).

## Circuit

`circuits/proof_of_funds.circom`: `balance` (private) ≥ `threshold` (public), both range-checked to 64 bits with `Num2Bits`. It has 200 constraints. Public signals are `["1", threshold]`.

## Use

```
npm install
npm test                  # proves and verifies with the committed artifacts
npm run export            # -> circuits/build/vk_arg.json, the proofmatch-contracts constructor arg
npm run export fixtures   # -> circuits/build/fixtures.rs, a real proof for proofmatch-contracts tests
```

The committed `circuits/build/` holds the artifacts behind the live testnet deployment: the `.r1cs`, the witness `.wasm`, `proof_of_funds_final.zkey` and `verification_key.json`. **proofmatch-app vendors these files.** Running `npm run setup` (which needs circom ≥ 2.2) makes a new proving key. After that you must redeploy the contract, regenerate the contract fixtures and re-vendor the app's `circuits/`.

## Trusted setup: demo-grade

The setup was run by a single party on a single machine. Whoever holds that machine's toxic waste could forge proofs. Before any real use, run a multi-party ceremony (at least 3 independent contributors plus a public beacon).

## Stellar features used

- **Proof system:** Groth16 over BLS12-381, which Soroban verifies natively through the CAP-0059 host functions (`bls12_381` pairing check, Protocol 22+).
- **Encoding:** `scripts/soroban_args.js` turns snarkjs output into the uncompressed, big-endian `G1Affine` (96 bytes) and `G2Affine` (192 bytes) layouts that `soroban-sdk` expects, with Fp2 coordinates ordered `c1 || c0`.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for how to claim an issue and which checks to run. Report security problems through [SECURITY.md](SECURITY.md). MIT licence.
