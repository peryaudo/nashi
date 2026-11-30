// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b7_truncating_int_other(_ r: Recorder) {
    let n0 = NSNumber(value: Double(-0.5))
    r.record("doubleMinus0_5", ["\(Int(truncating: n0))", "\(n0.intValue)"])
    let n1 = NSNumber(value: Int(-256))
    r.record("intMinus256", ["\(Int(truncating: n1))", "\(n1.intValue)"])
}
