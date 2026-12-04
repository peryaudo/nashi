// SPDX-License-Identifier: Apache-2.0
// B9: a bridged Swift dictionary and a native one of the same entries: isEqual(_:) both ways.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_b9_bridged_vs_native(_ r: Recorder) {
    let bridged = (["a": 1, "b": 2] as [String: Int]) as NSDictionary
    let made = native([("a", num(1)), ("b", num(2))])
    r.record("bridged_isEqual_native", bridged.isEqual(made))
    r.record("native_isEqual_bridged", made.isEqual(bridged))
}
