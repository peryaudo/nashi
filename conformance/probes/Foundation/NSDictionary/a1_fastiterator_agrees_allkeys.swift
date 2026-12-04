// SPDX-License-Identifier: Apache-2.0
// A1: whether the order of NSFastEnumerationIterator(d) agrees with allKeys.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_a1_fastiterator_agrees_allkeys(_ r: Recorder) {
    let d = native([("a", num(1)), ("b", num(2)), ("c", num(3)), ("d", num(4)), ("e", num(5))])
    var it = NSFastEnumerationIterator(d)
    var order: [String] = []
    while let x = it.next() { order.append((x as? String) ?? "?") }
    r.record("agree", order == d.allKeys.map { ($0 as? String) ?? "?" })
}
