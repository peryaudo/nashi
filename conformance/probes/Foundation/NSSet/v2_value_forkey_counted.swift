// SPDX-License-Identifier: Apache-2.0
// V2: value(forKey:) on a counted set holding one dictionary twice: count and class.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

/// An NSDictionary of one string key and a number.
private func dict(_ k: String, _ v: Int) -> NSDictionary { NSDictionary(object: NSNumber(value: v), forKey: NSString(string: k)) }

func probe_Foundation_NSSet_v2_value_forkey_counted(_ r: Recorder) {
    let d = dict("k", 5)
    let c = NSCountedSet(capacity: 0)
    c.add(d)
    c.add(d)
    let v = c.value(forKey: "k")
    r.record("count", (v as? NSSet)?.count ?? -1)
    r.record("is_nscountedset", kind(v, NSCountedSet.self))
    r.record("count_for_5", (v as? NSCountedSet)?.count(for: num(5)))
}
