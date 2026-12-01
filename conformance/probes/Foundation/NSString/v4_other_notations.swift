// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v4_other_notations(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let ints = ["0x1A", "0b11", "0o17", "010", "\u{FF11}\u{FF12}", "\u{661}\u{662}"]
    r.record("intValue", ints.map { Int(ns($0).intValue) })
    r.record("integerValue", ints.map { ns($0).integerValue })
    r.record("longLongValue", ints.map { ns($0).longLongValue })
    let doubles = ["0x1A", "0b11", "0o17", "010", "inf", "-inf", "+Inf", "infinity", "nan", "NaN", "-NaN", "+nan", "\u{FF11}\u{FF12}", "\u{661}\u{662}", "1e-400", "-0", "-0.0"]
    r.record("doubleValue", doubles.map { String(ns($0).doubleValue) })
    let huge = String(repeating: "9", count: 400)
    r.record("doubleValue_400_digits", [String(ns(huge).doubleValue), String(ns("-" + huge).doubleValue)])
}
