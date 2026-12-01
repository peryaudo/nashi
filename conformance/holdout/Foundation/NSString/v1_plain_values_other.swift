// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v1_plain_values_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func all6(_ t: String) -> [String] {
        let x = ns(t)
        return [String(x.doubleValue), String(x.floatValue), String(x.intValue), String(x.integerValue), String(x.longLongValue), String(x.boolValue)]
    }

    let texts = ["7", "-250", "0.5", "-0", " ", "x1"]
    r.record("double_float_int_integer_longlong_bool", texts.map { all6($0) })
}
