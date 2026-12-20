import std;
import math;
import nn_transformer from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let seqs = [0, 1, 2, 4];
    for si in 0..4 {
        let seq = seqs[si];
        for eps_ok in 0..2 {
            let ss = if seq < 1 { 1 } else { seq };
            var x: f64[>..] = [];
            for i in 0..(ss * 2) { x.push((i + 1) * 0.5); }
            let eps = if eps_ok == 1 { 1.0e-5 } else { 0.0 };
            let res = nn_transformer::transform_sequence(x[..], seq, 2, 0.2, eps);
            let expected = seq >= 1 && seq <= 4 && eps_ok == 1;
            let post = if expected {
                res.rc == 0 && res.seq == seq && res.dim == 2 && is_finite(res.out[0])
            } else {
                res.rc == 1
            };
            law(idx, expected, res.ok, post);
            idx += 1;
        }
    }
}
