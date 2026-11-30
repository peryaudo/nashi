// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c10_isEqual_root_numbers(_ r: Recorder) {
    let n = NSNumber(value: Int(1))
    r.record("int1", n.isEqual(NSNumber(value: Int(1))))
    r.record("double1", n.isEqual(NSNumber(value: Double(1.0))))
    r.record("true", n.isEqual(NSNumber(value: true)))
    r.record("int2", n.isEqual(NSNumber(value: Int(2))))
}
