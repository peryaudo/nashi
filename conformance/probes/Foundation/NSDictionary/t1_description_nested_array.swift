// SPDX-License-Identifier: Apache-2.0
// T1: description of a native dictionary: the exact string.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_t1_description_nested_array(_ r: Recorder) {
    let d = native([("a", NSArray(array: [num(1), num(2)]))])
    r.record("text", d.description)
}
