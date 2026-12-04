// SPDX-License-Identifier: Apache-2.0
// Q3: whether the hash of an empty dictionary equals the hash of {"a": 1}.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_q3_hash_empty_vs_one(_ r: Recorder) {
    r.record("same_hash", NSDictionary().hash == native([("a", num(1))]).hash)
}
