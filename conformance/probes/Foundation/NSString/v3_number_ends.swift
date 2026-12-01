// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v3_number_ends(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let ints = ["12abc", "12 34", "1,234", "3.9", "-3.9", "1e3"]
    r.record("intValue", ints.map { Int(ns($0).intValue) })
    r.record("integerValue", ints.map { ns($0).integerValue })
    r.record("longLongValue", ints.map { String(ns($0).longLongValue) })
    let doubles = ["12abc", "1,234", "1e3", "1e", "1e+", ".5", "5.", "-.5", "."]
    r.record("doubleValue", doubles.map { String(ns($0).doubleValue) })
}
