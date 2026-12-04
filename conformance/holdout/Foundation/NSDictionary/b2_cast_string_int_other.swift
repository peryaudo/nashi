// SPDX-License-Identifier: Apache-2.0
// B2: an NSDictionary of NSString keys and NSNumber integers cast as? [String: Int]: success and the pairs, sorted.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_b2_cast_string_int_other(_ r: Recorder) {
    let d = native([("p", num(-7)), ("q", num(0)), ("r", num(100))])
    let swift = d as? [String: Int]
    r.record("succeeds", swift != nil)
    r.record("pairs", (swift ?? [:]).map { "\($0.key)=\($0.value)" }.sorted())
}
