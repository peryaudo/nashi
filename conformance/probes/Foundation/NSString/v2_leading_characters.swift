// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v2_leading_characters(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func all6(_ t: String) -> [String] {
        let x = ns(t)
        return [String(x.doubleValue), String(x.floatValue), String(x.intValue), String(x.integerValue), String(x.longLongValue), String(x.boolValue)]
    }

    let texts = ["  5", "\t5", "\n5", "\u{A0}5", "\u{3000}5", "\u{2002}5", "\u{2007}5", "+5", "- 5", "--5", "+-5"]
    r.record("double_float_int_integer_longlong_bool", texts.map { all6($0) })
}
