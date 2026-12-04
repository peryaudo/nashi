// SPDX-License-Identifier: Apache-2.0
// B3: an NSDictionary whose value is NSNumber(value: true) cast as? [String: Bool]: nil or not, and the value.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

func probe_Foundation_NSDictionary_b3_bool_as_bool(_ r: Recorder) {
    let d = native([("a", NSNumber(value: true))])
    let swift = d as? [String: Bool]
    r.record("is_nil", swift == nil)
    r.record("value", swift.flatMap { $0["a"] })
}
