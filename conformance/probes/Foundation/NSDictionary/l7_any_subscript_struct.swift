// SPDX-License-Identifier: Apache-2.0
// L7: the subscript with a key of type Any given a struct of the probe that is not Hashable: nil or not. May end the process.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// A struct of the probe that is neither a class nor Hashable.
private struct Plain {
    let x: Int
}

func probe_Foundation_NSDictionary_l7_any_subscript_struct(_ r: Recorder) {
    let d = native([("a", num(1))])
    let v = d[Plain(x: 1)]
    r.record("is_nil", v == nil)
}
