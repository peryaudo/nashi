// SPDX-License-Identifier: Apache-2.0
// A1: whether the order of objectEnumerator() agrees with allValues.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_a1_objectenumerator_agrees_allvalues(_ r: Recorder) {
    let d = native([("a", num(1)), ("b", num(2)), ("c", num(3)), ("d", num(4)), ("e", num(5))])
    let order = d.objectEnumerator().allObjects.map { int($0) ?? -1 }
    r.record("agree", order == d.allValues.map { int($0) ?? -1 })
}
