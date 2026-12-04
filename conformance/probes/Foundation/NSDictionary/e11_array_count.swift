// SPDX-License-Identifier: Apache-2.0
// E11: d.count against Array(d).count.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_e11_array_count(_ r: Recorder) {
    let d = native([("a", num(1)), ("b", num(2)), ("c", num(3))])
    r.record("count", d.count)
    r.record("array_count", Array(d).count)
}
