// SPDX-License-Identifier: Apache-2.0
// O11: @sum.self over negative leastNonzeroMagnitude and 2.
import Foundation
import ProbeKit

func probe_Foundation_KVC_o11_sum_mixed_underflow_negative(_ r: Recorder) {
    let a = NSArray(array: [NSNumber(value: -Double.leastNonzeroMagnitude), NSNumber(value: 2)])
    let v = a.value(forKeyPath: "@sum.self") as? NSNumber
    r.record("present", v != nil)
    r.record("bits", v.map { String($0.doubleValue.bitPattern) })
    r.record("is_nan", v.map { $0.doubleValue.isNaN })
    r.record("is_zero", v.map { $0.doubleValue == 0 })
}
