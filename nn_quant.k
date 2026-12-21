namespace nn_quant;

import std;
import math;
import .internal.nn_quant_core;

struct QuantTensor {
    ok:      bool    = false,
    rc:      i64     = 0,
    n:       i64     = 0,
    scale:   f64     = 0.0,
    max_err: f64     = 0.0,
    q:       i64[16] = [0; 16],
}

inline fn quant_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid tensor length (1..16)"; }
    return "non-finite input element";
}

inline fn quantize(x: const f64[:]) -> QuantTensor {
    let n = x.len;
    if n < 1 || n > 16 {
        return QuantTensor { ok: false, rc: 1, .. };
    }
    var max_abs = 0.0;
    for i in 0..n {
        if !is_finite(x[i]) { return QuantTensor { ok: false, rc: 2, .. }; }
        let a = abs(x[i]);
        if a > max_abs { max_abs = a; }
    }
    let scale = if max_abs <= 1.0e-12 { 1.0 } else { max_abs / 127.0 };
    var out = QuantTensor { ok: true, rc: 0, n: n, scale: scale, .. };
    var mx_e = 0.0;
    for i in 0..n {
        let qi = nn_quant_core::round_clamp_i8(x[i] / scale);
        out.q[i] = qi;
        let deq = (qi * 1.0) * scale;
        let err = abs(deq - x[i]);
        if err > mx_e { mx_e = err; }
    }
    out.max_err = mx_e;
    return out;
}
