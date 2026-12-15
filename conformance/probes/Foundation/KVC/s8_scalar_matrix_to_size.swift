// SPDX-License-Identifier: Apache-2.0
// S8: both CGSize components after assignment from a scalar NSValue.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v = CGSize(width: 7, height: 9)
}

private func recordComponent(_ value: Double, key: String, in r: Recorder) {
    r.record(key + "_nonfinite", !value.isFinite)
    if value.isFinite {
        r.record(key, value)
    } else if value.isNaN {
        r.record(key, "nan")
    } else {
        r.record(key, value.sign == .minus ? "-infinity" : "+infinity")
    }
}

func probe_Foundation_KVC_s8_scalar_matrix_to_size(_ r: Recorder) {
    let inputs: [(String, Double)] = [
        ("positive_fraction", 1.5),
        ("negative_fraction", -2.5),
        ("nan", .nan),
        ("positive_infinity", .infinity),
        ("negative_infinity", -.infinity),
        ("greatest_finite", .greatestFiniteMagnitude),
    ]

    for (label, input) in inputs {
        let o = Holder()
        var scalar = input
        let boxed = NSValue(bytes: &scalar, objCType: "d")
        o.setValue(boxed, forKey: "v")
        recordComponent(Double(o.v.width), key: label + "_width", in: r)
        recordComponent(Double(o.v.height), key: label + "_height", in: r)
    }
}
