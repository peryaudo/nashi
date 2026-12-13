// SPDX-License-Identifier: Apache-2.0
// O11: @sum over values with two nil leaves.
import Foundation
import ProbeKit

private final class Line: NSObject {
    @objc var cost: NSNumber?
    init(_ cost: Int?) {
        self.cost = cost.map { NSNumber(value: $0) }
    }
}

func probe_Foundation_KVC_o11_sum_nil_other(_ r: Recorder) {
    let a = NSArray(array: [Line(nil), Line(10), Line(nil), Line(5)])
    r.record("as_double", a.value(forKeyPath: "@sum.cost") as? Double)
}
