import std;
import math;
import nn_transformer from "..";

fn main() {
    let x = [1.0, 2.0, 3.0, 4.0];
    let r = nn_transformer::transform_sequence(x[..], 2, 2, 0.5, 1.0e-5);
    assert(r.ok && r.seq == 2 && r.dim == 2 && is_finite(r.out[0]) && is_finite(r.out[3]));

    let bad = nn_transformer::transform_sequence(x[..], 2, 2, 0.5, 0.0);
    assert(!bad.ok && bad.rc == 1);
    assert(nn_transformer::transformer_diagnostic(bad.rc) == "invalid seq/dim (1..4) or eps");

    let b2 = nn_transformer::transform_sequence(x[..], 2, 3, 0.5, 1.0e-5);
    assert(!b2.ok && b2.rc == 2);
    assert(nn_transformer::transformer_diagnostic(0) == "ok");
    assert(nn_transformer::transformer_diagnostic(2) == "input sequence buffer mismatch");
    print("E2E OK");
}
