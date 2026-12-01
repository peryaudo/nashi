// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v2_leading_characters_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func all6(_ t: String) -> [String] {
        let x = ns(t)
        return [String(x.doubleValue), String(x.floatValue), String(x.intValue), String(x.integerValue), String(x.longLongValue), String(x.boolValue)]
    }

    let texts = ["\r\n8", " \t8", "\u{2003}8", "\u{202F}8", "+8", "-\t8", "++8", "-+8"]
    r.record("double_float_int_integer_longlong_bool", texts.map { all6($0) })
}
