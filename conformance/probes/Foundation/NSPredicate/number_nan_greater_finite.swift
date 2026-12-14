// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_number_nan_greater_finite(_ r: Recorder) {
    let predicate = NSPredicate(format: "lhs > rhs")
    let nan = NSNumber(value: Double.nan)
    let finiteOperands: [(String, Double)] = [
        ("belowNegativeOne", -Double.greatestFiniteMagnitude),
        ("negativeOne", -1),
        ("negativeFraction", -0.5),
        ("zero", 0),
        ("positiveOne", 1),
    ]
    for (name, value) in finiteOperands {
        let finite = NSNumber(value: value)
        r.record("nan_to_\(name)", predicate.evaluate(with: ["lhs": nan, "rhs": finite]))
        r.record("\(name)_to_nan", predicate.evaluate(with: ["lhs": finite, "rhs": nan]))
    }
}
