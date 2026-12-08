// SPDX-License-Identifier: Apache-2.0
// V1: value(forKey:) with every member lacking the key: class and count.
import Foundation
import ProbeKit

/// An NSDictionary of one string key and a number.
private func dict(_ k: String, _ v: Int) -> NSDictionary { NSDictionary(object: NSNumber(value: v), forKey: NSString(string: k)) }

func probe_Foundation_NSSet_v1_value_forkey_all_lacking(_ r: Recorder) {
    let s = NSSet(array: [dict("j", 1), dict("i", 2)])
    let v = s.value(forKey: "k")
    r.record("is_nsset", v is NSSet)
    r.record("count", (v as? NSSet)?.count ?? -1)
}
