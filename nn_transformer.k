namespace nn_transformer;

import std;
import math;
import .internal.nn_transformer_core;

struct TransformerOut {
    ok:  bool    = false,
    rc:  i64     = 0,
    seq: i64     = 0,
    dim: i64     = 0,
    out: f64[16] = [0.0; 16],
}

inline fn transformer_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid seq/dim (1..4) or eps"; }
    return "input sequence buffer mismatch";
}

inline fn transform_sequence(x: const f64[:], seq: i64, dim: i64, ffn_scale: f64, eps: f64) -> TransformerOut {
    if seq < 1 || seq > 4 || dim < 1 || dim > 4 || eps <= 0.0 {
        return TransformerOut { ok: false, rc: 1, .. };
    }
    if x.len != seq * dim {
        return TransformerOut { ok: false, rc: 2, .. };
    }
    var lx: f64[16] = [0.0; 16];
    for idx in 0..x.len { lx[idx & 15] = x[idx]; }
    var xn: f64[16] = [0.0; 16];
    for i in 0..seq { nn_transformer_core::layernorm_row(lx, i * dim, dim, eps, xn); }
    let inv_s = 1.0 / sqrt(dim * 1.0);
    var h: f64[16] = [0.0; 16];
    for i in 0..seq {
        let id = i * dim;
        var scores: f64[4] = [0.0; 4];
        var mx = -1.0e30;
        for j in 0..seq {
            let jd = j * dim;
            var dot = 0.0;
            for d in 0..dim { dot += xn[(id + d) & 15] * xn[(jd + d) & 15]; }
            scores[j] = dot * inv_s;
            if scores[j] > mx { mx = scores[j]; }
        }
        var wsum = 0.0;
        for j in 0..seq { scores[j] = exp(scores[j] - mx); wsum += scores[j]; }
        for d in 0..dim {
            var acc = 0.0;
            for j in 0..seq { acc += (scores[j] / wsum) * xn[(j * dim + d) & 15]; }
            let idx = (id + d) & 15;
            h[idx] = lx[idx] + acc;
        }
    }
    var out = TransformerOut { ok: true, rc: 0, seq: seq, dim: dim, .. };
    for i in 0..(seq * dim) {
        let ff = if h[i] > 0.0 { ffn_scale * h[i] } else { 0.0 };
        out.out[i] = h[i] + ff;
    }
    return out;
}
