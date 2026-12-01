// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v5_overflow(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("intValue", ["2147483648", "-2147483649", "99999999999"].map { Int(ns($0).intValue) })
    let thirty = String(repeating: "7", count: 30)
    let wide = ["9223372036854775808", "-9223372036854775809", thirty, "-" + thirty]
    r.record("longLongValue", wide.map { String(ns($0).longLongValue) })
    r.record("integerValue", wide.map { String(ns($0).integerValue) })
}
