// SPDX-License-Identifier: Apache-2.0
// V2: value(forKey: length) on the strings xyz, pq, rs, t: the numbers.
import Foundation
import ProbeKit

/// The members that are numbers, as integers, sorted.
private func ints(_ a: [Any]) -> [Int] { a.compactMap { ($0 as? NSNumber)?.intValue }.sorted() }

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_v2_value_forkey_length_other(_ r: Recorder) {
    let v = sset(["xyz", "pq", "rs", "t"]).value(forKey: "length") as? NSSet
    r.record("count", v?.count ?? -1)
    r.record("members", ints(v?.allObjects ?? []))
}
