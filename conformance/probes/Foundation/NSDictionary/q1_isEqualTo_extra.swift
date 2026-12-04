// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to: ["a": 1, "b": 2]) of {"a": NSNumber(value: 1)}.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_q1_isEqualTo_extra(_ r: Recorder) {
    let d = native([("a", num(1))])
    let other: [AnyHashable: Any] = ["a": 1, "b": 2]
    r.record("equal", d.isEqual(to: other))
}
