namespace nn_transformer_core;

import std;
import math;

fn layernorm_row(x: const f64[:], off: i64, dim: i64, eps: f64, dst: f64[:]) {
    var m = 0.0;
    for d in 0..dim { m += x[off + d]; }
    m /= (dim * 1.0);
    var v = 0.0;
    for d in 0..dim { let df = x[off + d] - m; v += df * df; }
    let inv = 1.0 / sqrt(v / (dim * 1.0) + eps);
    for d in 0..dim { dst[off + d] = (x[off + d] - m) * inv; }
}
