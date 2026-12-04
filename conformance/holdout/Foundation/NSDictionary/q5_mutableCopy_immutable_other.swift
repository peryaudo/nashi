// SPDX-License-Identifier: Apache-2.0
// Q5: mutableCopy() of an NSDictionary: identity, class, and the original's count after the copy gets another entry.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_q5_mutableCopy_immutable_other(_ r: Recorder) {
    let d: NSDictionary = native([("p", str("q")), ("r", str("s"))])
    let before = d.count
    let c = d.mutableCopy() as AnyObject
    r.record("identical", c === d)
    r.record("is_mutable", c.isKind(of: NSMutableDictionary.self))
    (c as? NSMutableDictionary)?.setObject(num(99), forKey: str("added"))
    r.record("original_count_change", d.count - before)
}
