namespace nn_quant_core;

import std;

inline fn round_clamp_i8(v: f64) -> i64 {
    var r: i64 = 0;
    if v >= 0.0 {
        while ((r + 1) * 1.0) <= v + 0.5 && r < 127 { r += 1; }
    } else {
        while ((r - 1) * 1.0) >= v - 0.5 && r > -127 { r -= 1; }
    }
    return r;
}
