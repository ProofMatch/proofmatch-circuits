// Checks the committed circuits/build artifacts are consistent: proofs from the .wasm + .zkey
// verify against verification_key.json, and the circuit rejects what it must reject.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import * as snarkjs from 'snarkjs';
import { readFileSync } from 'node:fs';
import { vkArg } from './soroban_args.js';

const B = new URL('../circuits/build/', import.meta.url);
const WASM = new URL('proof_of_funds_js/proof_of_funds.wasm', B).pathname;
const ZKEY = new URL('proof_of_funds_final.zkey', B).pathname;
const vk = JSON.parse(readFileSync(new URL('verification_key.json', B)));
const prove = (balance, threshold) => snarkjs.groth16.fullProve({ balance, threshold }, WASM, ZKEY);


test('vk is BLS12-381 with one public input', () => {
  assert.equal(vk.curve, 'bls12381');
  assert.equal(vk.IC.length, 3); // ic[0] + signals ["1", threshold]
  assert.equal(vkArg(vk).ic.length, 3);
});

test('balance >= threshold proves and verifies', async () => {
  for (const [bal, thr] of [['15000000000', '10000000000'], ['5', '5'], ['18446744073709551615', '0']]) {
    const { proof, publicSignals } = await prove(bal, thr);
    assert.deepEqual(publicSignals, ['1', thr]);
    assert.ok(await snarkjs.groth16.verify(vk, publicSignals, proof));
  }
});

test('proof does not verify under a relabelled threshold', async () => {
  const { proof } = await prove('15000000000', '10000000000');
  assert.equal(await snarkjs.groth16.verify(vk, ['1', '1'], proof), false);
});

test('circuit rejects balance < threshold and out-of-range values', async () => {
  await assert.rejects(prove('9', '10'));
  await assert.rejects(prove('18446744073709551616', '0')); // 2^64 fails the 64-bit range check
});
