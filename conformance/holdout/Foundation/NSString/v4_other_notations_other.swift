// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v4_other_notations_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let ints = ["0XfF", "0o7", "007", "\u{FF19}", "\u{966}\u{967}"]
    r.record("intValue", ints.map { Int(ns($0).intValue) })
    r.record("integerValue", ints.map { ns($0).integerValue })
    r.record("longLongValue", ints.map { ns($0).longLongValue })
    let doubles = ["0XfF", "0o7", "007", "INF", "+inf", "-Infinity", "NAN", "-nan", "\u{FF19}", "\u{966}\u{967}", "-1e-500", "-0e5", "-.0"]
    r.record("doubleValue", doubles.map { String(ns($0).doubleValue) })
    let huge = String(repeating: "9", count: 350)
    r.record("doubleValue_400_digits", [String(ns(huge).doubleValue), String(ns("-" + huge).doubleValue)])
}
