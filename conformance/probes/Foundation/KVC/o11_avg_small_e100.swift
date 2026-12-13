// SPDX-License-Identifier: Apache-2.0
// O11: @avg.self over a single 1e-100.
import Foundation
import ProbeKit

func probe_Foundation_KVC_o11_avg_small_e100(_ r: Recorder) {
    let a = NSArray(array: [NSNumber(value: 1e-100)])
    let v = a.value(forKeyPath: "@avg.self") as? NSNumber
    r.record("present", v != nil)
    r.record("bits", v.map { String($0.doubleValue.bitPattern) })
    r.record("is_nan", v.map { $0.doubleValue.isNaN })
}
