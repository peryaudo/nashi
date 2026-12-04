// SPDX-License-Identifier: Apache-2.0
// E8: makeIterator(): next() until nil, the pairs sorted, then nil again.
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

func probe_Foundation_NSDictionary_e8_iterator_three(_ r: Recorder) {
    let d = native([("a", num(1)), ("b", num(2)), ("c", num(3))])
    let it = d.makeIterator()
    var pairs: [String] = []
    while let p = it.next() {
        pairs.append("\((p.key as? String) ?? "?")=\(int(p.value) ?? -1)")
    }
    r.record("pairs", pairs.sorted())
    r.record("again_nil", it.next() == nil)
}
