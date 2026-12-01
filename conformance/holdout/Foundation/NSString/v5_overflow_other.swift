// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v5_overflow_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("intValue", ["4294967296", "-3000000000", "2147483647"].map { Int(ns($0).intValue) })
    let thirty = String(repeating: "7", count: 25)
    let wide = ["18446744073709551616", "-9223372036854775808", thirty, "-" + thirty]
    r.record("longLongValue", wide.map { String(ns($0).longLongValue) })
    r.record("integerValue", wide.map { String(ns($0).integerValue) })
}
