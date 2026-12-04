// SPDX-License-Identifier: Apache-2.0
// B10: NSDictionary(dictionary:) given an NSDictionary: the count and isEqual(_:) the source.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_b10_init_dictionary_nsdictionary(_ r: Recorder) {
    let source = native([("a", num(1)), ("b", num(2))])
    let d = NSDictionary(dictionary: source)
    r.record("count", d.count)
    r.record("equal", d.isEqual(source))
}
