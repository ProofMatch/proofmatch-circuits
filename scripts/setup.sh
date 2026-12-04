#!/usr/bin/env bash
# Compile the circuit for BLS12-381 and run a SINGLE-PARTY trusted setup (demo-grade only).
set -euo pipefail
cd "$(dirname "$0")/../circuits"
mkdir -p build
circom proof_of_funds.circom --r1cs --wasm --sym -p bls12381 -o build
S="node $PWD/../node_modules/snarkjs/cli.js"
cd build
# 2^10 = 1024 >= ~200 constraints
[ -f pot10_final.ptau ] || {
  $S powersoftau new bls12-381 10 pot10_0000.ptau
  $S powersoftau contribute pot10_0000.ptau pot10_0001.ptau --name=proofmatch -e="$(head -c 64 /dev/urandom | xxd -p | tr -d '\n')"
  $S powersoftau prepare phase2 pot10_0001.ptau pot10_final.ptau
}
$S groth16 setup proof_of_funds.r1cs pot10_final.ptau proof_of_funds_0000.zkey
$S zkey contribute proof_of_funds_0000.zkey proof_of_funds_final.zkey --name=proofmatch -e="$(head -c 64 /dev/urandom | xxd -p | tr -d '\n')"
$S zkey export verificationkey proof_of_funds_final.zkey verification_key.json
rm -f pot10_0000.ptau pot10_0001.ptau proof_of_funds_0000.zkey
$S r1cs info proof_of_funds.r1cs | grep -i constraints
