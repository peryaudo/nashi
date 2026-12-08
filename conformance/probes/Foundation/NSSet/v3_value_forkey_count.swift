// SPDX-License-Identifier: Apache-2.0
// V3: value(forKey: count) on a set of two dictionaries without that key: a set or a number.
import Foundation
import ProbeKit

/// An NSDictionary of one string key and a number.
private func dict(_ k: String, _ v: Int) -> NSDictionary { NSDictionary(object: NSNumber(value: v), forKey: NSString(string: k)) }

func probe_Foundation_NSSet_v3_value_forkey_count(_ r: Recorder) {
    let s = NSSet(array: [dict("j", 1), dict("i", 2)])
    let v = s.value(forKey: "count")
    r.record("is_nsset", v is NSSet)
    r.record("set_count", (v as? NSSet)?.count)
    r.record("number", (v as? NSNumber)?.intValue)
}
