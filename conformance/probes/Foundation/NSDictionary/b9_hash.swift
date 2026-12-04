// SPDX-License-Identifier: Apache-2.0
// B9: whether a bridged Swift dictionary and a native one of the same entries have equal hashes.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_b9_hash(_ r: Recorder) {
    let bridged = (["a": 1, "b": 2] as [String: Int]) as NSDictionary
    let made = native([("a", num(1)), ("b", num(2))])
    r.record("same_hash", bridged.hash == made.hash)
}
