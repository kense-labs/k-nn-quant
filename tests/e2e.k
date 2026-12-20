import std;
import math;
import nn_quant from "..";

fn main() {
    let x = [-1.27, 0.0, 0.635, 1.27];
    let r = nn_quant::quantize(x[..]);
    assert(r.ok && abs(r.scale - 0.01) < 1.0e-12 && r.q[0] == -127 && r.q[3] == 127 && r.max_err <= 0.5 * r.scale + 1.0e-9);

    var empty: f64[>..] = [];
    let bad = nn_quant::quantize(empty[..]);
    assert(!bad.ok && bad.rc == 1);
    assert(nn_quant::quant_diagnostic(bad.rc) == "invalid tensor length (1..16)");

    let nf = [exp(1000.0)];
    let b2 = nn_quant::quantize(nf[..]);
    assert(!b2.ok && b2.rc == 2);
    assert(nn_quant::quant_diagnostic(0) == "ok");
    assert(nn_quant::quant_diagnostic(2) == "non-finite input element");
    print("E2E OK");
}
