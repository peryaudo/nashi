// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b14_truncating_bool_with_other_ways(_ r: Recorder) {
    let literal: NSNumber = 5.5
    r.record("fromLiteral5_5", Bool(truncating: literal))
    let two = NSNumber(value: Int(2))
    r.record("truncatingInt2", Bool(truncating: two))
    r.record("castInt2", (two as? Bool).map { String($0) } ?? "nil")
    r.record("exactlyInt2", Bool(exactly: two).map { String($0) } ?? "nil")
}
