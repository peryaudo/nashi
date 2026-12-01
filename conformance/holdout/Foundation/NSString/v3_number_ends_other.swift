// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v3_number_ends_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let ints = ["7x", "9\t1", "2.000", "0.99", "-0.99", "2E2"]
    r.record("intValue", ints.map { Int(ns($0).intValue) })
    r.record("integerValue", ints.map { ns($0).integerValue })
    r.record("longLongValue", ints.map { String(ns($0).longLongValue) })
    let doubles = ["7x", "2,5", "2E2", "3E", "3e-", ".25", "8.", "-.25", "-."]
    r.record("doubleValue", doubles.map { String(ns($0).doubleValue) })
}
