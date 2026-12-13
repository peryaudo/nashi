// SPDX-License-Identifier: Apache-2.0
// O11: sums and averages with nonfinite and extreme doubles.
import Foundation
import ProbeKit

private final class Item: NSObject {
    @objc var n: NSNumber?
    init(_ d: Double) { self.n = NSNumber(value: d) }
}

private func answer(_ op: String, _ ds: [Double]) -> NSNumber? {
    NSArray(array: ds.map { Item($0) }).value(forKeyPath: "@\(op).n") as? NSNumber
}

func probe_Foundation_KVC_o11_sum_nonfinite(_ r: Recorder) {
    r.record("sum_nan_is_nan", answer("sum", [1, .nan])?.doubleValue.isNaN)
    r.record("sum_inf_is_nan", answer("sum", [1, .infinity])?.doubleValue.isNaN)
    r.record("sum_inf_ninf_is_nan", answer("sum", [.infinity, -.infinity])?.doubleValue.isNaN)
    r.record("avg_inf_is_nan", answer("avg", [1, .infinity])?.doubleValue.isNaN)
    r.record("sum_greatest_is_nan", answer("sum", [.greatestFiniteMagnitude, 1])?.doubleValue.isNaN)
    r.record("sum_least_is_nan", answer("sum", [.leastNonzeroMagnitude, 1])?.doubleValue.isNaN)
}
