// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b8_unlabelled_init_double(_ r: Recorder) {
    let n0 = NSNumber(value: Double(3.99))
    r.record("double3_99", ["\(Double(n0))", "\(Double(truncating: n0))"])
    let n1 = NSNumber(value: UInt64.max)
    r.record("uint64Max", ["\(Double(n1))", "\(Double(truncating: n1))"])
    let n2 = NSNumber(value: Int(2))
    r.record("int2", ["\(Double(n2))", "\(Double(truncating: n2))"])
}
