// SPDX-License-Identifier: Apache-2.0
// T2: description of a one-entry dictionary whose value is NSNumber(value: 2.25): the exact string.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

func probe_Foundation_NSDictionary_t2_value_number_fraction_other(_ r: Recorder) {
    let d = native([("k", NSNumber(value: 2.25))])
    r.record("text", d.description)
}
