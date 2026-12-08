// SPDX-License-Identifier: Apache-2.0
// V1: value(forKey:) with two members of four lacking the key: count and whether any member is NSNull.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// The members that are numbers, as integers, sorted.
private func ints(_ a: [Any]) -> [Int] { a.compactMap { ($0 as? NSNumber)?.intValue }.sorted() }

func probe_Foundation_NSSet_v1_value_forkey_one_lacking_other(_ r: Recorder) {
    let mk: (String, Int) -> NSDictionary = { NSDictionary(object: num($1), forKey: str($0)) }
    let s = NSSet(array: [mk("w", 1), mk("v", 2), mk("w", 3), mk("u", 4)])
    let v = s.value(forKey: "w") as? NSSet
    r.record("count", v?.count ?? -1)
    r.record("has_null", v?.allObjects.contains { $0 is NSNull } ?? false)
    r.record("members", ints(v?.allObjects ?? []))
}
