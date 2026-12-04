// SPDX-License-Identifier: Apache-2.0
// S3: whether every argument keysSortedByValue(comparator:) passes to the comparator is one of the values.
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

func probe_Foundation_NSDictionary_s3_comparator_arguments_are_values(_ r: Recorder) {
    let d = native([("a", num(3)), ("b", num(1)), ("c", num(2))])
    var onlyValues = true
    _ = d.keysSortedByValue(comparator: { a, b in
        for x in [a, b] where !(x is NSNumber) { onlyValues = false }
        return (int(a) ?? 0) < (int(b) ?? 0) ? .orderedAscending : ((int(a) ?? 0) > (int(b) ?? 0) ? .orderedDescending : .orderedSame)
    })
    r.record("only_values", onlyValues)
}
