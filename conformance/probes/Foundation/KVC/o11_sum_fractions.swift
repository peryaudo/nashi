// SPDX-License-Identifier: Apache-2.0
// O11: sum and average of ordinary fractional doubles (one step short of nonfinite inputs).
import Foundation
import ProbeKit

private final class Item: NSObject {
    @objc var n: NSNumber?
    init(_ d: Double) { self.n = NSNumber(value: d) }
}

func probe_Foundation_KVC_o11_sum_fractions(_ r: Recorder) {
    let a = NSArray(array: [0.5, 0.25, 1.125].map { Item($0) })
    r.record("sum", (a.value(forKeyPath: "@sum.n") as? NSNumber)?.doubleValue)
    r.record("avg", (a.value(forKeyPath: "@avg.n") as? NSNumber)?.doubleValue)
}
