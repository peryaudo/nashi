// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b17_unlabelled_init_bool_with_other_ways(_ r: Recorder) {
    let literal: NSNumber = 5.5
    r.record("fromLiteral5_5", Bool(literal))
    let two = NSNumber(value: Int(2))
    r.record("unlabelledInt2", Bool(two))
    r.record("castInt2", (two as? Bool).map { String($0) } ?? "nil")
}
