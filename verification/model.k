import std;
import nn_quant from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let ns = [0, 1, 4, 16];
    for ni in 0..4 {
        let n = ns[ni];
        for zero in 0..2 {
            var x: f64[>..] = [];
            for i in 0..n { x.push(if zero == 1 { 0.0 } else { ((i % 3) - 1) * 1.5 }); }
            let res = nn_quant::quantize(x[..]);
            let expected = n >= 1 && n <= 16;
            var post = !expected && res.rc == 1;
            if expected {
                var in_i8 = true;
                for i in 0..n { if res.q[i] < -127 || res.q[i] > 127 { in_i8 = false; } }
                post = res.rc == 0 && in_i8 && res.max_err <= 0.5 * res.scale + 1.0e-9;
            }
            law(idx, expected, res.ok, post);
            idx += 1;
        }
    }
}
