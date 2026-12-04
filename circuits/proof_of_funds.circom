pragma circom 2.0.0;

include "../node_modules/circomlib/circuits/comparators.circom";
include "../node_modules/circomlib/circuits/bitify.circom";

// Proves a private balance >= a public threshold without revealing the balance.
template ProofOfFunds(n) {
    signal input balance;   // private
    signal input threshold; // public
    signal output ok;

    // GreaterEqThan only bounds the *difference*; range-check both inputs explicitly.
    component balanceBits = Num2Bits(n);
    balanceBits.in <== balance;
    component thresholdBits = Num2Bits(n);
    thresholdBits.in <== threshold;

    component geq = GreaterEqThan(n);
    geq.in[0] <== balance;
    geq.in[1] <== threshold;
    ok <== geq.out;
    ok === 1; // unsatisfiable unless balance >= threshold
}

component main {public [threshold]} = ProofOfFunds(64);
