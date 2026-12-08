// SPDX-License-Identifier: Apache-2.0
// V1: value(forKey: n) on four dictionaries with n 3, 3, 4, 5: class, count and members.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// The members that are numbers, as integers, sorted.
private func ints(_ a: [Any]) -> [Int] { a.compactMap { ($0 as? NSNumber)?.intValue }.sorted() }

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

/// An NSDictionary of one string key and a number.
private func dict(_ k: String, _ v: Int) -> NSDictionary { NSDictionary(object: NSNumber(value: v), forKey: NSString(string: k)) }

func probe_Foundation_NSSet_v1_value_forkey_three_other(_ r: Recorder) {
    let s = NSSet(array: [dict("n", 3), NSDictionary(objects: [num(3), num(0)], forKeys: [str("n"), str("o")]), dict("n", 4), dict("n", 5)])
    let v = s.value(forKey: "n")
    r.record("is_nsset", v is NSSet)
    r.record("is_nsmutableset", kind(v, NSMutableSet.self))
    r.record("count", (v as? NSSet)?.count ?? -1)
    r.record("members", ints((v as? NSSet)?.allObjects ?? []))
}
