// SPDX-License-Identifier: Apache-2.0
// S6: keysOfEntries(passingTest:) keeping the even values: the keys, sorted.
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

func probe_Foundation_NSDictionary_s6_keysOfEntries_filter(_ r: Recorder) {
    let d = native([("a", num(1)), ("b", num(2)), ("c", num(3)), ("d", num(4))])
    let keys = d.keysOfEntries(passingTest: { _, v, _ in (int(v) ?? 0) % 2 == 0 })
    r.record("keys", keys.compactMap { $0.base as? String }.sorted())
}
