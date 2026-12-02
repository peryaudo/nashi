// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b17_unlabelled_init_int_with_other_ways(_ r: Recorder) {
    let i: Int = 42
    r.record("fromCast", String(Int(i as NSNumber)))
    let literal: NSNumber = 5.5
    r.record("fromLiteral5_5", String(Int(literal)))
    let cut = NSNumber(value: Double(3.99))
    r.record("unlabelled3_99", String(Int(cut)))
    r.record("cast3_99", (cut as? Int).map { String($0) } ?? "nil")
}
