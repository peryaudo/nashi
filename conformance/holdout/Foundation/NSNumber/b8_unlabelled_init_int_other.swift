// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b8_unlabelled_init_int_other(_ r: Recorder) {
    let n0 = NSNumber(value: Double(-7.5))
    r.record("doubleMinus7_5", ["\(Int(n0))", "\(Int(truncating: n0))"])
    let n1 = NSNumber(value: Int(300))
    r.record("int300", ["\(Int(n1))", "\(Int(truncating: n1))"])
}
