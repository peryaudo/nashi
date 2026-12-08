// SPDX-License-Identifier: Apache-2.0
// V1: value(forKey:) with one member lacking the key: count and whether any member is NSNull.
import Foundation
import ProbeKit

/// The members that are numbers, as integers, sorted.
private func ints(_ a: [Any]) -> [Int] { a.compactMap { ($0 as? NSNumber)?.intValue }.sorted() }

/// An NSDictionary of one string key and a number.
private func dict(_ k: String, _ v: Int) -> NSDictionary { NSDictionary(object: NSNumber(value: v), forKey: NSString(string: k)) }

func probe_Foundation_NSSet_v1_value_forkey_one_lacking(_ r: Recorder) {
    let s = NSSet(array: [dict("k", 1), dict("k", 2), dict("j", 3)])
    let v = s.value(forKey: "k") as? NSSet
    r.record("count", v?.count ?? -1)
    r.record("has_null", v?.allObjects.contains { $0 is NSNull } ?? false)
    r.record("members", ints(v?.allObjects ?? []))
}
