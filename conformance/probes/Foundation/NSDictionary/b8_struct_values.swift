// SPDX-License-Identifier: Apache-2.0
// B8: [String: P] with P a struct of the probe cast as NSDictionary: the count, the struct read back by key and from allValues.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// A struct of the probe, neither a class nor a bridged type.
private struct Payload {
    let n: Int
}

func probe_Foundation_NSDictionary_b8_struct_values(_ r: Recorder) {
    let swift: [String: Payload] = ["a": Payload(n: 7)]
    let d = swift as NSDictionary
    r.record("count", d.count)
    r.record("by_key", (d.object(forKey: str("a")) as? Payload)?.n)
    r.record("from_all_values", (d.allValues.first as? Payload)?.n)
}
