// SPDX-License-Identifier: Apache-2.0
// K4: whether for (k, v) in d builds on an NSDictionary; the pairs it yields, sorted.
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

func probe_Foundation_NSDictionary_k4_for_in_tuple_other(_ r: Recorder) {
    let d = native([("x", num(5)), ("y", num(6)), ("z", num(7))])
    var seen: [String] = []
    for (k, v) in d {
        seen.append("\((k as? String) ?? "?")=\(int(v).map(String.init) ?? "?")")
    }
    r.record("pairs", seen.sorted())
}
