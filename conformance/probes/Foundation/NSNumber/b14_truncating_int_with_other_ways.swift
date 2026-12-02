// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b14_truncating_int_with_other_ways(_ r: Recorder) {
    let i: Int = 42
    r.record("fromCast", String(Int(truncating: i as NSNumber)))
    let literal: NSNumber = 5.5
    r.record("fromLiteral5_5", String(Int(truncating: literal)))
    let cut = NSNumber(value: Double(3.99))
    r.record("rebuilt3_99IsEqual", NSNumber(value: Int(truncating: cut)).isEqual(to: cut))
    let whole = NSNumber(value: Double(42.0))
    r.record("rebuilt42_0IsEqual", NSNumber(value: Int(truncating: whole)).isEqual(to: whole))
    r.record("truncating3_99", String(Int(truncating: cut)))
    r.record("cast3_99", (cut as? Int).map { String($0) } ?? "nil")
    r.record("exactly3_99", Int(exactly: cut).map { String($0) } ?? "nil")
}
